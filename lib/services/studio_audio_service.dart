import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'i18n_service.dart';

/// Vrsta zvuka metronoma.
enum MetronomeSoundType {
  woodblock,
  studioClick,
  hiHat,
  silentVisual;

  String label(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.en:
        switch (this) {
          case MetronomeSoundType.woodblock:
            return 'Woodblock';
          case MetronomeSoundType.studioClick:
            return 'Studio Click (DAW)';
          case MetronomeSoundType.hiHat:
            return 'Sticks / Hi-Hat';
          case MetronomeSoundType.silentVisual:
            return 'Visual Flash Only';
        }
      case AppLanguage.de:
        switch (this) {
          case MetronomeSoundType.woodblock:
            return 'Holzblock';
          case MetronomeSoundType.studioClick:
            return 'Studio-Klick (DAW)';
          case MetronomeSoundType.hiHat:
            return 'Hi-Hat / Sticks';
          case MetronomeSoundType.silentVisual:
            return 'Nur visuell (Stumm)';
        }
      case AppLanguage.fr:
        switch (this) {
          case MetronomeSoundType.woodblock:
            return 'Woodblock';
          case MetronomeSoundType.studioClick:
            return 'Clic Studio';
          case MetronomeSoundType.hiHat:
            return 'Baguettes / Charleston';
          case MetronomeSoundType.silentVisual:
            return 'Visuel uniquement';
        }
      case AppLanguage.es:
        switch (this) {
          case MetronomeSoundType.woodblock:
            return 'Bloque de madera';
          case MetronomeSoundType.studioClick:
            return 'Click de estudio';
          case MetronomeSoundType.hiHat:
            return 'Baquetas / Hi-Hat';
          case MetronomeSoundType.silentVisual:
            return 'Solo visual';
        }
      case AppLanguage.sr:
        return labelSr;
    }
  }

  String get labelSr {
    switch (this) {
      case MetronomeSoundType.woodblock:
        return 'Drveni blok (Woodblock)';
      case MetronomeSoundType.studioClick:
        return 'Studijski klik (DAW)';
      case MetronomeSoundType.hiHat:
        return 'Palice / Hi-Hat';
      case MetronomeSoundType.silentVisual:
        return 'Samo vizuelni blic (Mute)';
    }
  }
}

/// Servis za sintetizovanje i reprodukciju zvuka metronoma, referentnih tonova
/// žica za štimer i čitanje frekvencije sa mikrofona u realnom vremenu.
class StudioAudioService {
  StudioAudioService._();
  static final StudioAudioService instance = StudioAudioService._();

  static const MethodChannel _methodChannel = MethodChannel(
    'rs.antonijevic.rig_master/studio_audio',
  );
  static const EventChannel _pitchEventChannel = EventChannel(
    'rs.antonijevic.rig_master/pitch_stream',
  );

  final Map<String, Uint8List> _wavCache = {};
  StreamSubscription<dynamic>? _pitchSub;

  /// Reprodukuje jedan otkucaj metronoma.
  Future<void> playMetronomeTick({
    required MetronomeSoundType soundType,
    required bool isAccent,
    required bool isSubdivision,
    required bool hapticsEnabled,
  }) async {
    if (hapticsEnabled) {
      if (isAccent) {
        HapticFeedback.mediumImpact();
      } else if (!isSubdivision) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.selectionClick();
      }
    }

    if (soundType == MetronomeSoundType.silentVisual) return;

    final key =
        'v2_tick_${soundType.name}_${isAccent ? "acc" : (isSubdivision ? "sub" : "reg")}';
    final wav = _wavCache.putIfAbsent(
      key,
      () => _synthesizeClickWav(
        soundType: soundType,
        isAccent: isAccent,
        isSubdivision: isSubdivision,
      ),
    );

    try {
      final ok = await _methodChannel.invokeMethod<bool>('playWav', {
        'key': key,
        'wav': wav,
        'isTone': false,
      });
      if (ok != true) {
        await SystemSound.play(SystemSoundType.click);
      }
    } catch (_) {
      await SystemSound.play(SystemSoundType.click);
    }
  }

  /// Reprodukuje referentni ton žice zadate frekvencije u Hz (za štimovanje po sluhu).
  Future<void> playReferenceStringTone({
    required double frequencyHz,
    int durationMs = 2600,
  }) async {
    HapticFeedback.selectionClick();
    final roundedFreq = (frequencyHz * 100).round() / 100.0;
    final key = 'v2_tone_${roundedFreq}_$durationMs';
    final wav = _wavCache.putIfAbsent(
      key,
      () => _synthesizePluckedStringWav(
        frequencyHz: roundedFreq,
        durationMs: durationMs,
      ),
    );

    try {
      await _methodChannel.invokeMethod<bool>('playWav', {
        'key': key,
        'wav': wav,
        'isTone': true,
      });
    } catch (_) {
      await SystemSound.play(SystemSoundType.click);
    }
  }

  Future<void> stopReferenceTone() async {
    try {
      await _methodChannel.invokeMethod<bool>('stopTone');
    } catch (_) {}
  }

  /// Pokreće detekciju visine tona sa mikrofona i poziva [onPitch] sa `(frequencyHz, rms)`.
  Future<bool> startMicrophonePitchDetection({
    required void Function(double frequencyHz, double rms) onPitch,
  }) async {
    await stopMicrophonePitchDetection();
    try {
      final started =
          await _methodChannel.invokeMethod<bool>('startPitchDetection') ??
              false;
      if (!started) return false;

      _pitchSub = _pitchEventChannel.receiveBroadcastStream().listen((event) {
        if (event is Map) {
          final freq = (event['frequency'] as num?)?.toDouble() ?? 0.0;
          final rms = (event['rms'] as num?)?.toDouble() ?? 0.0;
          onPitch(freq, rms);
        }
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stopMicrophonePitchDetection() async {
    await _pitchSub?.cancel();
    _pitchSub = null;
    try {
      await _methodChannel.invokeMethod<bool>('stopPitchDetection');
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // PCM WAV SINTEZA U MEMORIJI (44.1 kHz, 16-bit Mono)
  // ---------------------------------------------------------------------------

  double _tanh(double x) {
    if (x > 9.0) return 1.0;
    if (x < -9.0) return -1.0;
    final e2x = math.exp(2.0 * x);
    return (e2x - 1.0) / (e2x + 1.0);
  }

  Uint8List _synthesizeClickWav({
    required MetronomeSoundType soundType,
    required bool isAccent,
    required bool isSubdivision,
  }) {
    const sampleRate = 44100;
    const durationSec = 0.068; // 68 ms pun, glasan studijski udarac
    final numSamples = (sampleRate * durationSec).round();
    final pcm = Int16List(numSamples);
    final rng = math.Random(isAccent ? 101 : 202);

    final double baseFreq = switch (soundType) {
      MetronomeSoundType.woodblock =>
        isAccent ? 1280.0 : (isSubdivision ? 760.0 : 940.0),
      MetronomeSoundType.studioClick =>
        isAccent ? 1760.0 : (isSubdivision ? 980.0 : 1240.0),
      MetronomeSoundType.hiHat =>
        isAccent ? 3100.0 : (isSubdivision ? 2200.0 : 2650.0),
      MetronomeSoundType.silentVisual => 880.0,
    };

    final double ampScale = isAccent ? 1.0 : (isSubdivision ? 0.68 : 0.90);

    for (var i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final env =
          math.exp(-t * (soundType == MetronomeSoundType.hiHat ? 58.0 : 40.0));
      final transient = math.exp(-t * 220.0);
      double sample;

      if (soundType == MetronomeSoundType.hiHat) {
        final noise = (rng.nextDouble() * 2.0 - 1.0) * 0.85;
        final metallic = math.sin(2.0 * math.pi * baseFreq * t) * 0.65 +
            math.sin(2.0 * math.pi * (baseFreq * 1.48) * t) * 0.45 +
            math.sin(2.0 * math.pi * 1450.0 * t) * transient * 0.55;
        sample = (noise + metallic) * env;
      } else if (soundType == MetronomeSoundType.woodblock) {
        // Realističan i glasan drveni klik sa udarnim tranzijentom u opsegu 900-2400 Hz
        final pitchEnv = 1.0 + 0.24 * math.exp(-t * 240.0);
        final fundamental = math.sin(2.0 * math.pi * baseFreq * pitchEnv * t);
        final bodyResonance =
            0.65 * math.sin(2.0 * math.pi * (baseFreq * 1.85) * t);
        final clickTransient =
            0.55 * math.sin(2.0 * math.pi * (baseFreq * 2.9) * t) * transient;
        sample = (fundamental + bodyResonance + clickTransient) * env;
      } else {
        // Studio DAW Click (Pro Tools / Logic stil — probija kroz svaki miks)
        final fundamental = math.sin(2.0 * math.pi * baseFreq * t);
        final harmonic2 =
            0.70 * math.sin(2.0 * math.pi * (baseFreq * 2.0) * t);
        final harmonic3 =
            0.45 * math.sin(2.0 * math.pi * (baseFreq * 3.0) * t) * transient;
        sample = (fundamental + harmonic2 + harmonic3) * env;
      }

      // Studijski soft-clipping limiter (tanh) za maksimalnu RMS glasnoću bez izobličenja
      final limited = _tanh(sample * 2.35) / _tanh(2.35);
      final v = (limited * ampScale * 32600.0).round().clamp(-32767, 32767);
      pcm[i] = v;
    }

    return _encodeMono16BitWav(pcm, sampleRate);
  }

  Uint8List _synthesizePluckedStringWav({
    required double frequencyHz,
    required int durationMs,
  }) {
    const sampleRate = 44100;
    final numSamples = ((sampleRate * durationMs) / 1000.0).round();
    final pcm = Int16List(numSamples);
    final durationSec = durationMs / 1000.0;

    // Zvučnici telefona (naročito iPhone) fizički slabo reprodukuju frekvencije ispod ~280 Hz.
    // Zato generišemo bogatu harmonijsku seriju (do 10. harmonika) sa pojačanjem harmonika
    // koji padaju u opseg 320 Hz – 2200 Hz (psihoakustični "missing fundamental" efekat +
    // puna čujnost osnovnog tona i viših oktava na zvučniku telefona).
    const harmonicCount = 10;
    final weights = List<double>.filled(harmonicCount + 1, 0.0);
    // Fiksni fazni pomaci po harmoniku sprečavaju pikove u jednoj tački i daju
    // mnogo veću prosečnu (RMS) glasnoću.
    const phases = <double>[
      0.0,
      0.0,
      1.15,
      2.45,
      0.65,
      3.80,
      1.95,
      4.55,
      0.90,
      2.85,
      5.10,
    ];

    for (var k = 1; k <= harmonicCount; k++) {
      final harmFreq = frequencyHz * k;
      if (harmFreq > 5500.0) {
        weights[k] = 0.0;
        continue;
      }

      double w;
      if (frequencyHz < 95.0) {
        // Bas žice i niska E2 (30 - 95 Hz): snažni 2..8 harmonici u 250-1500 Hz zoni
        w = switch (k) {
          1 => 0.70,
          2 => 1.00,
          3 => 0.95,
          4 => 0.85,
          5 => 0.72,
          6 => 0.58,
          7 => 0.42,
          8 => 0.30,
          _ => 0.18,
        };
      } else if (frequencyHz < 220.0) {
        // A2 (110 Hz), D3 (146.8 Hz), G3 (196 Hz): snažan osnovni ton + 2..6 harmonik
        w = switch (k) {
          1 => 0.90,
          2 => 1.00,
          3 => 0.85,
          4 => 0.65,
          5 => 0.45,
          6 => 0.30,
          _ => 0.14,
        };
      } else {
        // B3 (246.9 Hz), E4 (329.6 Hz), A4 (440 Hz): jasan osnovni ton + topli harmonici
        w = switch (k) {
          1 => 1.00,
          2 => 0.82,
          3 => 0.58,
          4 => 0.36,
          5 => 0.20,
          _ => 0.08,
        };
      }

      // Dodatni boost za harmonike u najglasnijem opsegu zvučnika telefona (350 - 2000 Hz)
      if (harmFreq >= 320.0 && harmFreq <= 2000.0) {
        w *= 1.35;
      }
      weights[k] = w;
    }

    double weightRms = 0.0;
    for (var k = 1; k <= harmonicCount; k++) {
      weightRms += weights[k] * weights[k];
    }
    final rmsNorm = math.sqrt(weightRms.clamp(0.01, 100.0));

    for (var i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      // Brzi attack (5 ms), dug i glasan sustain tokom celog trajanja + meki fade-out na kraju
      final attack = (t < 0.005) ? (t / 0.005) : 1.0;
      final fadeOut = (t > durationSec - 0.18)
          ? ((durationSec - t) / 0.18).clamp(0.0, 1.0)
          : 1.0;
      final sustainBody = (0.72 * math.exp(-t * 0.48) + 0.38) * fadeOut;
      final pluckBrightness = math.exp(-t * 1.35) * fadeOut;

      final w0 = 2.0 * math.pi * frequencyHz * t;
      double sum = 0.0;
      for (var k = 1; k <= harmonicCount; k++) {
        final wk = weights[k];
        if (wk <= 0.0) continue;
        final envK = (k <= 4) ? sustainBody : (0.55 * sustainBody + 0.45 * pluckBrightness);
        sum += math.sin(k * w0 + phases[k]) * wk * envK;
      }

      final normalized = (sum / rmsNorm) * attack;
      // Studijski tanh maximizer podiže prosečnu (RMS) glasnoću referentnog tona na maksimum
      final maximized = _tanh(normalized * 2.15) / _tanh(2.15);
      final val = (maximized * 32600.0).round().clamp(-32767, 32767);
      pcm[i] = val;
    }

    return _encodeMono16BitWav(pcm, sampleRate);
  }

  Uint8List _encodeMono16BitWav(Int16List samples, int sampleRate) {
    final dataBytes = samples.length * 2;
    final totalLength = 44 + dataBytes;
    final buffer = ByteData(totalLength);

    void writeAscii(int offset, String s) {
      for (var i = 0; i < s.length; i++) {
        buffer.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeAscii(0, 'RIFF');
    buffer.setUint32(4, 36 + dataBytes, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    buffer.setUint32(16, 16, Endian.little); // PCM chunk size
    buffer.setUint16(20, 1, Endian.little); // AudioFormat = 1 (PCM)
    buffer.setUint16(22, 1, Endian.little); // NumChannels = 1 (Mono)
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little); // ByteRate
    buffer.setUint16(32, 2, Endian.little); // BlockAlign
    buffer.setUint16(34, 16, Endian.little); // BitsPerSample = 16
    writeAscii(36, 'data');
    buffer.setUint32(40, dataBytes, Endian.little);

    for (var i = 0; i < samples.length; i++) {
      buffer.setInt16(44 + i * 2, samples[i], Endian.little);
    }

    return buffer.buffer.asUint8List();
  }
}
