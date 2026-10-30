import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, FlutterStreamHandler {
  private var players: [String: AVAudioPlayer] = [:]
  private var activeTonePlayer: AVAudioPlayer?
  private var audioEngine: AVAudioEngine?
  private var pitchEventSink: FlutterEventSink?
  private var isListeningPitch = false

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "StudioAudioPlugin") {
      let messenger = registrar.messenger()
      let methodChannel = FlutterMethodChannel(
        name: "rs.antonijevic.rig_master/studio_audio",
        binaryMessenger: messenger
      )
      let eventChannel = FlutterEventChannel(
        name: "rs.antonijevic.rig_master/pitch_stream",
        binaryMessenger: messenger
      )

      eventChannel.setStreamHandler(self)

      methodChannel.setMethodCallHandler { [weak self] call, result in
        guard let self = self else {
          result(nil)
          return
        }
        switch call.method {
        case "playWav":
          guard let args = call.arguments as? [String: Any],
                let key = args["key"] as? String,
                let typedData = args["wav"] as? FlutterStandardTypedData else {
            result(false)
            return
          }
          let isTone = (args["isTone"] as? Bool) ?? false
          self.playWavData(key: key, data: typedData.data, isTone: isTone)
          result(true)

        case "stopTone":
          self.activeTonePlayer?.stop()
          self.activeTonePlayer = nil
          result(true)

        case "startPitchDetection":
          self.startPitchDetection(result: result)

        case "stopPitchDetection":
          self.stopPitchDetection()
          result(true)

        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  private func ensurePlaybackSession() {
    let session = AVAudioSession.sharedInstance()
    if isListeningPitch {
      try? session.setCategory(
        .playAndRecord,
        mode: .default,
        options: [.defaultToSpeaker, .allowBluetooth, .mixWithOthers]
      )
      try? session.overrideOutputAudioPort(.speaker)
      try? session.setActive(true)
    } else {
      try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
      try? session.setActive(true)
    }
  }

  private func playWavData(key: String, data: Data, isTone: Bool) {
    ensurePlaybackSession()
    if isTone {
      activeTonePlayer?.stop()
      if let player = try? AVAudioPlayer(data: data) {
        player.volume = 1.0
        player.prepareToPlay()
        player.play()
        activeTonePlayer = player
      }
      return
    }

    if let cached = players[key] {
      if cached.isPlaying {
        cached.pause()
      }
      cached.volume = 1.0
      cached.currentTime = 0
      cached.play()
    } else if let player = try? AVAudioPlayer(data: data) {
      player.volume = 1.0
      player.prepareToPlay()
      players[key] = player
      player.play()
    }
  }

  // MARK: - FlutterStreamHandler (Microphone Pitch Detection)

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    self.pitchEventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    self.pitchEventSink = nil
    stopPitchDetection()
    return nil
  }

  private func startPitchDetection(result: @escaping FlutterResult) {
    let session = AVAudioSession.sharedInstance()
    session.requestRecordPermission { [weak self] granted in
      DispatchQueue.main.async {
        guard let self = self else { return }
        if !granted {
          result(false)
          return
        }
        let started = self.beginAudioEngineTap()
        result(started)
      }
    }
  }

  private func beginAudioEngineTap() -> Bool {
    stopPitchDetection()
    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(
        .playAndRecord,
        mode: .default,
        options: [.defaultToSpeaker, .allowBluetooth, .mixWithOthers]
      )
      try session.overrideOutputAudioPort(.speaker)
      try session.setActive(true)
    } catch {
      return false
    }

    let engine = AVAudioEngine()
    let inputNode = engine.inputNode
    let format = inputNode.outputFormat(forBus: 0)
    guard format.sampleRate > 0 && format.channelCount > 0 else {
      return false
    }

    inputNode.installTap(onBus: 0, bufferSize: 4096, format: format) { [weak self] buffer, _ in
      guard let self = self,
            let channelData = buffer.floatChannelData?[0] else { return }
      let frameLength = Int(buffer.frameLength)
      if frameLength < 1024 { return }

      var sumSquares: Float = 0
      for i in 0..<frameLength {
        let s = channelData[i]
        sumSquares += s * s
      }
      let rms = sqrt(sumSquares / Float(frameLength))
      if rms < 0.006 {
        DispatchQueue.main.async {
          self.pitchEventSink?(["frequency": 0.0, "rms": Double(rms)])
        }
        return
      }

      let freq = self.detectFundamentalFrequency(
        samples: channelData,
        count: frameLength,
        sampleRate: Double(format.sampleRate)
      )
      DispatchQueue.main.async {
        self.pitchEventSink?([
          "frequency": freq,
          "rms": Double(rms)
        ])
      }
    }

    do {
      try engine.start()
      self.audioEngine = engine
      self.isListeningPitch = true
      return true
    } catch {
      inputNode.removeTap(onBus: 0)
      return false
    }
  }

  private func stopPitchDetection() {
    if let engine = audioEngine {
      engine.inputNode.removeTap(onBus: 0)
      engine.stop()
    }
    audioEngine = nil
    isListeningPitch = false
    let session = AVAudioSession.sharedInstance()
    try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
    try? session.setActive(true)
  }

  /// Normalized autocorrelation / YIN-inspired fundamental pitch detector (30 Hz – 1100 Hz).
  private func detectFundamentalFrequency(
    samples: UnsafePointer<Float>,
    count: Int,
    sampleRate: Double
  ) -> Double {
    let minFreq = 30.0
    let maxFreq = 1100.0
    let maxLag = min(Int(sampleRate / minFreq), count / 2)
    let minLag = max(Int(sampleRate / maxFreq), 2)
    if maxLag <= minLag { return 0.0 }

    let window = min(count / 2, 2048)
    var diff = [Float](repeating: 0, count: maxLag + 1)
    for lag in minLag...maxLag {
      var sum: Float = 0
      for i in 0..<window {
        let delta = samples[i] - samples[i + lag]
        sum += delta * delta
      }
      diff[lag] = sum
    }

    // Cumulative mean normalized difference
    var cmnd = [Float](repeating: 1.0, count: maxLag + 1)
    var runningSum: Float = 0
    for lag in 1...maxLag {
      runningSum += diff[lag]
      if runningSum > 0 && lag >= minLag {
        cmnd[lag] = diff[lag] * Float(lag) / runningSum
      }
    }

    let threshold: Float = 0.18
    var bestLag = -1
    var lag = minLag
    while lag < maxLag {
      if cmnd[lag] < threshold {
        while lag + 1 < maxLag && cmnd[lag + 1] < cmnd[lag] {
          lag += 1
        }
        bestLag = lag
        break
      }
      lag += 1
    }

    if bestLag < 0 {
      var minVal: Float = 999.0
      for l in minLag...maxLag {
        if cmnd[l] < minVal {
          minVal = cmnd[l]
          bestLag = l
        }
      }
      if minVal > 0.45 { return 0.0 }
    }

    guard bestLag > minLag && bestLag < maxLag else {
      return bestLag > 0 ? sampleRate / Double(bestLag) : 0.0
    }

    // Parabolic interpolation for sub-sample precision
    let s0 = Double(cmnd[bestLag - 1])
    let s1 = Double(cmnd[bestLag])
    let s2 = Double(cmnd[bestLag + 1])
    let denom = 2.0 * (2.0 * s1 - s2 - s0)
    var refinedLag = Double(bestLag)
    if abs(denom) > 1e-9 {
      refinedLag += (s2 - s0) / denom
    }
    return sampleRate / refinedLag
  }
}
