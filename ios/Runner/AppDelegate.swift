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
  private var pitchRingBuffer: [Float] = []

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
        mode: .measurement,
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
      // .measurement disables iOS input AGC and voice signal coloration for accurate pitch tracking
      try session.setCategory(
        .playAndRecord,
        mode: .measurement,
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

    let analysisSize = 4096
    self.pitchRingBuffer = []
    self.pitchRingBuffer.reserveCapacity(analysisSize * 2)

    inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
      guard let self = self,
            let channelData = buffer.floatChannelData?[0] else { return }
      let frameLength = Int(buffer.frameLength)
      if frameLength <= 0 { return }

      // Append to sliding 4096-sample ring buffer so Low E / Bass always has full resolution
      let slice = UnsafeBufferPointer(start: channelData, count: frameLength)
      self.pitchRingBuffer.append(contentsOf: slice)
      if self.pitchRingBuffer.count > analysisSize {
        self.pitchRingBuffer.removeFirst(self.pitchRingBuffer.count - analysisSize)
      }
      if self.pitchRingBuffer.count < analysisSize { return }

      // Remove DC offset and compute RMS
      var mean: Double = 0
      for i in 0..<analysisSize {
        mean += Double(self.pitchRingBuffer[i])
      }
      mean /= Double(analysisSize)

      var centered = [Float](repeating: 0, count: analysisSize)
      var sumSquares: Double = 0
      for i in 0..<analysisSize {
        let c = self.pitchRingBuffer[i] - Float(mean)
        centered[i] = c
        sumSquares += Double(c * c)
      }
      let rms = sqrt(sumSquares / Double(analysisSize))
      if rms < 0.002 {
        DispatchQueue.main.async {
          self.pitchEventSink?(["frequency": 0.0, "rms": rms])
        }
        return
      }

      let freq = self.detectFundamentalFrequency(
        samples: centered,
        count: analysisSize,
        sampleRate: Double(format.sampleRate)
      )
      DispatchQueue.main.async {
        self.pitchEventSink?([
          "frequency": freq,
          "rms": rms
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
    pitchRingBuffer.removeAll(keepingCapacity: false)
    let session = AVAudioSession.sharedInstance()
    try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
    try? session.setActive(true)
  }

  /// Exact YIN fundamental pitch detector (30 Hz – 1100 Hz) with low-pass pre-filter.
  private func detectFundamentalFrequency(
    samples: [Float],
    count: Int,
    sampleRate: Double
  ) -> Double {
    let minFreq = 30.0
    let maxFreq = 1100.0
    let maxLag = min(Int(sampleRate / minFreq), count / 2)
    let minLag = max(Int(sampleRate / maxFreq), 2)
    if maxLag <= minLag { return 0.0 }

    // Gentle 1-pole low-pass filter (~1200 Hz) to suppress pick clicks & high harmonics
    let rc = 1.0 / (2.0 * Double.pi * 1200.0)
    let dt = 1.0 / sampleRate
    let alpha = Float(dt / (rc + dt))
    var filtered = [Float](repeating: 0, count: count)
    var prev = samples[0]
    filtered[0] = prev
    for i in 1..<count {
      prev += alpha * (samples[i] - prev)
      filtered[i] = prev
    }

    let window = min(count - maxLag, 2048)
    if window <= 0 { return 0.0 }

    // Exact YIN difference function from lag = 1...maxLag
    var diff = [Float](repeating: 0, count: maxLag + 1)
    for lag in 1...maxLag {
      var sum: Float = 0
      for i in 0..<window {
        let delta = filtered[i] - filtered[i + lag]
        sum += delta * delta
      }
      diff[lag] = sum
    }

    // Exact YIN Cumulative Mean Normalized Difference (CMND)
    var cmnd = [Float](repeating: 1.0, count: maxLag + 1)
    var runningSum: Float = 0
    for lag in 1...maxLag {
      runningSum += diff[lag]
      cmnd[lag] = runningSum > 0 ? (diff[lag] * Float(lag) / runningSum) : 1.0
    }

    let threshold: Float = 0.15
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
      if minVal > 0.35 { return 0.0 }
    }

    // Sub-octave fundamental check: only switch to 2*bestLag if strictly much deeper
    if bestLag * 2 < maxLag {
      let startSearch = max(minLag, bestLag * 2 - 4)
      let endSearch = min(maxLag - 1, bestLag * 2 + 4)
      var doubleLag = bestLag * 2
      var doubleMin = cmnd[doubleLag]
      for l in startSearch...endSearch {
        if cmnd[l] < doubleMin {
          doubleMin = cmnd[l]
          doubleLag = l
        }
      }
      if doubleMin < cmnd[bestLag] * 0.72 {
        bestLag = doubleLag
      }
    }

    guard bestLag > minLag && bestLag < maxLag else {
      return bestLag > 0 ? sampleRate / Double(bestLag) : 0.0
    }

    // Parabolic interpolation for sub-sample precision (clamped to [-0.5, 0.5])
    let s0 = Double(cmnd[bestLag - 1])
    let s1 = Double(cmnd[bestLag])
    let s2 = Double(cmnd[bestLag + 1])
    let denom = 2.0 * (2.0 * s1 - s2 - s0)
    var refinedLag = Double(bestLag)
    if abs(denom) > 1e-9 {
      let shift = max(-0.5, min(0.5, (s2 - s0) / denom))
      refinedLag += shift
    }
    return sampleRate / refinedLag
  }
}
