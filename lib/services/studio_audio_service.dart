import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';

/// Vrsta zvuka metronoma.
enum MetronomeSoundType {
  woodblock,
  studioClick,
  hiHat,
  silentVisual;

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
        'tick_${soundType.name}_${isAccent ? "acc" : (isSubdivision ? "sub" : "reg")}';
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
    int durationMs = 2400,
  }) async {
    HapticFeedback.selectionClick();
    final roundedFreq = (frequencyHz * 100).round() / 100.0;
    final key = 'tone_${roundedFreq}_$durationMs';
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

  Uint8List _synthesizeClickWav({
    required MetronomeSoundType soundType,
    required bool isAccent,
    required bool isSubdivision,
  }) {
    const sampleRate = 44100;
    const durationSec = 0.045; // 45 ms kratak, precizan studijski udarac
    final numSamples = (sampleRate * durationSec).round();
    final pcm = Int16List(numSamples);
    final rng = math.Random(isAccent ? 101 : 202);

    final double baseFreq = switch (soundType) {
      MetronomeSoundType.woodblock =>
        isAccent ? 1180.0 : (isSubdivision ? 660.0 : 860.0),
      MetronomeSoundType.studioClick =>
        isAccent ? 1680.0 : (isSubdivision ? 880.0 : 1120.0),
      MetronomeSoundType.hiHat =>
        isAccent ? 3200.0 : (isSubdivision ? 2100.0 : 2600.0),
      MetronomeSoundType.silentVisual => 880.0,
    };

    final double ampScale = isAccent ? 0.92 : (isSubdivision ? 0.42 : 0.70);

    for (var i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final env = math.exp(-t * (soundType == MetronomeSoundType.hiHat ? 95.0 : 75.0));
      double sample;

      if (soundType == MetronomeSoundType.hiHat) {
        final noise = (rng.nextDouble() * 2.0 - 1.0) * 0.75;
        final metallic = math.sin(2.0 * math.pi * baseFreq * t) * 0.45 +
            math.sin(2.0 * math.pi * (baseFreq * 1.41) * t) * 0.25;
        sample = (noise + metallic) * env;
      } else if (soundType == MetronomeSoundType.woodblock) {
        // Blagi pitch-drop na samom početku udarca za realističan drveni klik
        final pitchEnv = 1.0 + 0.18 * math.exp(-t * 280.0);
        final fundamental = math.sin(2.0 * math.pi * baseFreq * pitchEnv * t);
        final overtone =
            0.35 * math.sin(2.0 * math.pi * (baseFreq * 2.4) * t) * math.exp(-t * 160.0);
        sample = (fundamental + overtone) * env;
      } else {
        // Studio DAW Click
        final fundamental = math.sin(2.0 * math.pi * baseFreq * t);
        final harmonic = 0.4 * math.sin(2.0 * math.pi * (baseFreq * 2.0) * t);
        sample = (fundamental + harmonic) * env;
      }

      final v = (sample * ampScale * 30000.0).round().clamp(-32767, 32767);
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

    // Za niske bas frekvencije (< 90 Hz) pojačavamo više harmonike kako bi se
    // ton jasno čuo i na zvučniku telefona.
    final isLowBass = frequencyHz < 95.0;
    final h1Weight = isLowBass ? 0.55 : 0.75;
    final h2Weight = isLowBass ? 0.65 : 0.42;
    final h3Weight = isLowBass ? 0.42 : 0.22;
    final h4Weight = isLowBass ? 0.24 : 0.10;
    final h5Weight = isLowBass ? 0.12 : 0.05;
    final norm = h1Weight + h2Weight + h3Weight + h4Weight + h5Weight;

    for (var i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      // Brzi attack (8 ms) + prirodni eksponencijalni decay žice
      final attack = (t < 0.008) ? (t / 0.008) : 1.0;
      final bodyDecay = math.exp(-t * 1.45);
      final brightDecay = math.exp(-t * 3.6);

      final w = 2.0 * math.pi * frequencyHz * t;
      final s1 = math.sin(w) * h1Weight * bodyDecay;
      final s2 = math.sin(2.0 * w) * h2Weight * bodyDecay;
      final s3 = math.sin(3.0 * w) * h3Weight * brightDecay;
      final s4 = math.sin(4.0 * w) * h4Weight * brightDecay;
      final s5 = math.sin(5.0 * w) * h5Weight * brightDecay;

      final combined = ((s1 + s2 + s3 + s4 + s5) / norm) * attack;
      final val = (combined * 28500.0).round().clamp(-32767, 32767);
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
