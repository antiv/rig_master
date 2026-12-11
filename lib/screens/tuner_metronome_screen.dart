import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/gear_item.dart';
import '../models/rig_preset.dart';
import '../models/tuning_preset.dart';
import '../services/i18n_service.dart';
import '../services/studio_audio_service.dart';
import '../theme.dart';
import '../widgets/gear_silhouette_icon.dart';

enum StudioToolTab {
  tuner,
  metronome,
}

enum BeatAccentState {
  accent,
  normal,
  muted;

  BeatAccentState get next {
    switch (this) {
      case BeatAccentState.accent:
        return BeatAccentState.normal;
      case BeatAccentState.normal:
        return BeatAccentState.muted;
      case BeatAccentState.muted:
        return BeatAccentState.accent;
    }
  }
}

/// Ekran i vidžet sa profesionalnim štimerom (Tuner) i metronomom (Metronome).
/// Može se otvoriti:
/// 1) Direktno iz prikaza pesme (`PresetDetailScreen` ili `Sačuvani tonovi`) sa unapred
///    podešenim tempom, taktom, instrumentom i štimom te numere.
/// 2) Samostalno iz glavne navigacije (`Štimer & BPM` tab) ili iz `Moja oprema` garaže.
class TunerMetronomeScreen extends StatefulWidget {
  const TunerMetronomeScreen({
    super.key,
    this.initialTab = StudioToolTab.tuner,
    this.songPreset,
    this.initialGear,
    this.userGear = const [],
    this.savedPresets = const [],
    this.embeddedInTab = false,
  });

  final StudioToolTab initialTab;
  final SongRigPreset? songPreset;
  final GearItem? initialGear;
  final List<GearItem> userGear;
  final List<SongRigPreset> savedPresets;
  final bool embeddedInTab;

  /// Otvara puni ekran Štimera ili Metronoma podešen za prosleđenu pesmu i/ili instrument.
  static Future<void> open(
    BuildContext context, {
    StudioToolTab initialTab = StudioToolTab.tuner,
    SongRigPreset? songPreset,
    GearItem? initialGear,
    List<GearItem> userGear = const [],
    List<SongRigPreset> savedPresets = const [],
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TunerMetronomeScreen(
          initialTab: initialTab,
          songPreset: songPreset,
          initialGear: initialGear,
          userGear: userGear,
          savedPresets: savedPresets,
          embeddedInTab: false,
        ),
      ),
    );
  }

  @override
  State<TunerMetronomeScreen> createState() => _TunerMetronomeScreenState();
}

class _TunerMetronomeScreenState extends State<TunerMetronomeScreen> {
  final _audio = StudioAudioService.instance;
  late StudioToolTab _activeTab;

  // --- Kontekst numere / instrumenta ---
  SongRigPreset? _activeSong;
  GearItem? _selectedGarageInstrument;

  // --- Stanje Štimera (Tuner) ---
  late TunerInstrumentType _instrumentType;
  late TuningPreset _selectedTuning;
  bool _chromaticMode = false;
  int _a4CalibrationHz = 440;
  TuningStringSpec? _lockedString;
  final Set<int> _tunedStrings = {};

  bool _micListening = false;
  bool _micPermissionDeniedOrUnavailable = false;
  bool _repeatReferenceTone = false;
  Timer? _referenceLoopTimer;
  double _detectedFrequencyHz = 0.0;
  final List<double> _recentFreqWindow = [];
  DateTime? _lastValidPitchAt;

  /// Za interaktivnu proveru i fino podešavanje kada mikrofon miruje
  double _manualTestCentsOffset = 0.0;

  // --- Stanje Metronoma (Metronome) ---
  bool _metronomePlaying = false;
  int _bpm = 120;
  int? _songBaseBpm;
  int _speedPercent = 100;
  String _timeSignature = '4/4';
  int _subdivision = 1; // 1 = četvrtine, 2 = osmine, 3 = triole, 4 = šesnaestine
  List<BeatAccentState> _beatStates = [
    BeatAccentState.accent,
    BeatAccentState.normal,
    BeatAccentState.normal,
    BeatAccentState.normal,
  ];
  int _currentBeatIndex = -1;
  int _currentSubIndex = 0;
  MetronomeSoundType _soundType = MetronomeSoundType.woodblock;
  bool _hapticsEnabled = true;
  Timer? _metronomeTimer;
  final List<DateTime> _tapTimestamps = [];

  static const List<String> _kTimeSignatures = [
    '4/4',
    '3/4',
    '2/4',
    '6/8',
    '5/4',
    '7/8',
    '12/8',
  ];

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _activeSong = widget.songPreset;
    _selectedGarageInstrument = widget.initialGear;

    _applyInitialContext();
  }

  void _applyInitialContext() {
    final preset = _activeSong;
    final sectionGuitar =
        (preset != null && preset.sections.isNotEmpty)
            ? preset.sections.first.guitarSetup
            : null;

    // Ako nemamo eksplicitni GearItem ali imamo ID iz pesme, potraži u garaži
    if (_selectedGarageInstrument == null && sectionGuitar != null) {
      for (final g in widget.userGear) {
        if (g.id == sectionGuitar.gearId ||
            g.fullName == sectionGuitar.gearName) {
          _selectedGarageInstrument = g;
          break;
        }
      }
    }

    final resolvedTuning = resolveTuningPreset(
      songTuning: preset?.tuning,
      gear: _selectedGarageInstrument,
      gearName: sectionGuitar?.gearName,
      gearSubType: sectionGuitar?.subType,
    );

    _instrumentType = resolvedTuning.instrumentType;
    _selectedTuning = resolvedTuning;
    _lockedString = resolvedTuning.strings.first;
    _tunedStrings.clear();
    _manualTestCentsOffset = 0.0;

    if (preset != null) {
      _bpm = preset.tempoBpm.clamp(30, 260);
      _songBaseBpm = _bpm;
      _speedPercent = 100;
      _setTimeSignature(
        _kTimeSignatures.contains(preset.timeSignature)
            ? preset.timeSignature
            : '4/4',
      );
    } else {
      _setTimeSignature(_timeSignature);
    }
  }

  @override
  void dispose() {
    _metronomeTimer?.cancel();
    _metronomeTimer = null;
    _stopReferenceLoop();
    _audio.stopMicrophonePitchDetection();
    _audio.stopReferenceTone();
    super.dispose();
  }

  // ===========================================================================
  // LOGIKA ŠTIMERA (TUNER)
  // ===========================================================================

  void _selectInstrumentFromGarage(GearItem gear) {
    final resolved = resolveTuningPreset(
      songTuning: _activeSong?.tuning,
      gear: gear,
    );
    setState(() {
      _selectedGarageInstrument = gear;
      _instrumentType = resolved.instrumentType;
      _selectedTuning = resolved;
      _lockedString = resolved.strings.first;
      _tunedStrings.clear();
      _manualTestCentsOffset = 0.0;
    });
    _playSelectedStringReference();
  }

  void _selectInstrumentFamily(TunerInstrumentType family) {
    final presets = tuningsForInstrument(family);
    if (presets.isEmpty) return;
    setState(() {
      _selectedGarageInstrument = null;
      _instrumentType = family;
      _selectedTuning = presets.first;
      _lockedString = presets.first.strings.first;
      _tunedStrings.clear();
      _manualTestCentsOffset = 0.0;
    });
  }

  void _selectTuningPreset(TuningPreset preset) {
    setState(() {
      _selectedTuning = preset;
      _instrumentType = preset.instrumentType;
      _lockedString = preset.strings.first;
      _tunedStrings.clear();
      _manualTestCentsOffset = 0.0;
    });
  }

  Future<void> _toggleMicrophoneTuner() async {
    if (_micListening) {
      await _audio.stopMicrophonePitchDetection();
      if (!mounted) return;
      setState(() {
        _micListening = false;
        _detectedFrequencyHz = 0.0;
        _recentFreqWindow.clear();
        _lastValidPitchAt = null;
      });
      return;
    }

    _stopReferenceLoop();
    final started = await _audio.startMicrophonePitchDetection(
      onPitch: (freq, rms) {
        if (!mounted) return;
        final now = DateTime.now();
        if (freq >= 28.0 && freq <= 1150.0) {
          _lastValidPitchAt = now;
          _recentFreqWindow.add(freq);
          if (_recentFreqWindow.length > 5) {
            _recentFreqWindow.removeAt(0);
          }
          final sorted = List<double>.from(_recentFreqWindow)..sort();
          final median = sorted[sorted.length ~/ 2];

          double smoothed = median;
          if (_detectedFrequencyHz > 25.0) {
            final centsDiff =
                (1200.0 * (math.log(median / _detectedFrequencyHz) / math.ln2))
                    .abs();
            if (centsDiff < 80.0) {
              // Eksponencijalno peglanje sitnih oscilacija da igla i tekst ne skaču
              smoothed = (_detectedFrequencyHz * 0.65) + (median * 0.35);
            } else {
              // Nova žica / nota — resetuj prozor na novu frekvenciju
              _recentFreqWindow
                ..clear()
                ..add(freq);
            }
          }

          if ((smoothed - _detectedFrequencyHz).abs() >= 0.05) {
            setState(() {
              _detectedFrequencyHz = smoothed;
            });
          }
        } else if (rms < 0.0025) {
          // Zadrži poslednje očitavanje ~1.2s nakon što žica utihne kako UI ne bi treperio
          final lastAt = _lastValidPitchAt;
          if (lastAt != null &&
              now.difference(lastAt).inMilliseconds >= 1200 &&
              _detectedFrequencyHz != 0.0) {
            setState(() {
              _recentFreqWindow.clear();
              _detectedFrequencyHz = 0.0;
              _lastValidPitchAt = null;
            });
          }
        }
      },
    );

    if (!mounted) return;
    setState(() {
      _micListening = started;
      _micPermissionDeniedOrUnavailable = !started;
    });
  }

  void _selectAndPlayString(TuningStringSpec str) {
    setState(() {
      _lockedString = str;
      _manualTestCentsOffset = 0.0;
    });
    _playSelectedStringReference();
  }

  void _playSelectedStringReference() {
    final str = _lockedString ?? _selectedTuning.strings.first;
    final hz = str.frequencyForA4(_a4CalibrationHz.toDouble());
    _audio.playReferenceStringTone(frequencyHz: hz);
  }

  void _toggleRepeatReferenceLoop(bool enabled) {
    _stopReferenceLoop();
    setState(() => _repeatReferenceTone = enabled);
    if (enabled) {
      _playSelectedStringReference();
      _referenceLoopTimer = Timer.periodic(
        const Duration(milliseconds: 2500),
        (_) {
          if (!mounted || !_repeatReferenceTone) return;
          _playSelectedStringReference();
        },
      );
    }
  }

  void _stopReferenceLoop() {
    _referenceLoopTimer?.cancel();
    _referenceLoopTimer = null;
    _repeatReferenceTone = false;
  }

  PitchMatchResult _currentPitchDisplay() {
    final activeStr = _lockedString ?? _selectedTuning.strings.first;
    final targetHz = activeStr.frequencyForA4(_a4CalibrationHz.toDouble());

    if (_micListening && _detectedFrequencyHz > 25.0) {
      if (_chromaticMode) {
        return analyzeChromaticPitch(
          _detectedFrequencyHz,
          a4Hz: _a4CalibrationHz.toDouble(),
        );
      }
      // Ako je okinuta žica blizu trenutno izabrane žice (±130 centi), drži fokus na njoj;
      // u suprotnom automatski prepoznaj najbližu žicu iz aktivnog štima.
      final centsToLocked =
          (1200.0 * (math.log(_detectedFrequencyHz / targetHz) / math.ln2))
              .abs();
      return analyzePresetPitch(
        _detectedFrequencyHz,
        _selectedTuning,
        lockedString: centsToLocked <= 130.0 ? activeStr : null,
        a4Hz: _a4CalibrationHz.toDouble(),
      );
    }

    // Referentni / interaktivni prikaz za izabranu žicu
    final simulatedHz =
        targetHz * math.pow(2.0, _manualTestCentsOffset / 1200.0);
    return PitchMatchResult(
      detectedHz: simulatedHz,
      targetHz: targetHz,
      noteName: activeStr.note,
      octave: activeStr.octave,
      cents: _manualTestCentsOffset,
      matchedString: activeStr,
    );
  }

  // ===========================================================================
  // LOGIKA METRONOMA (METRONOME)
  // ===========================================================================

  int _beatsCountForSignature(String sig) {
    final parts = sig.split('/');
    final top = int.tryParse(parts.first) ?? 4;
    return top.clamp(1, 12);
  }

  void _setTimeSignature(String sig) {
    final count = _beatsCountForSignature(sig);
    final newStates = List<BeatAccentState>.generate(count, (i) {
      if (i == 0) return BeatAccentState.accent;
      if (sig == '6/8' && i == 3) return BeatAccentState.accent;
      if (sig == '12/8' && (i == 3 || i == 6 || i == 9)) {
        return BeatAccentState.accent;
      }
      return BeatAccentState.normal;
    });

    setState(() {
      _timeSignature = sig;
      _beatStates = newStates;
      if (_currentBeatIndex >= count) {
        _currentBeatIndex = 0;
      }
    });

    if (_metronomePlaying) {
      _restartMetronomeTimer();
    }
  }

  void _setBpm(int newBpm, {bool updateSpeedPercent = true}) {
    final clamped = newBpm.clamp(30, 260);
    setState(() {
      _bpm = clamped;
      if (updateSpeedPercent && _songBaseBpm != null && _songBaseBpm! > 0) {
        _speedPercent = ((clamped / _songBaseBpm!) * 100).round();
      }
    });
    if (_metronomePlaying) {
      _restartMetronomeTimer();
    }
  }

  void _applyPracticeSpeedPercent(int percent) {
    final base = _songBaseBpm ?? _bpm;
    _songBaseBpm ??= base;
    final targetBpm = ((base * percent) / 100.0).round().clamp(30, 260);
    setState(() {
      _speedPercent = percent;
      _bpm = targetBpm;
    });
    if (_metronomePlaying) {
      _restartMetronomeTimer();
    }
  }

  void _handleTapTempo() {
    HapticFeedback.lightImpact();
    final now = DateTime.now();
    if (_tapTimestamps.isNotEmpty &&
        now.difference(_tapTimestamps.last).inMilliseconds > 2500) {
      _tapTimestamps.clear();
    }
    _tapTimestamps.add(now);
    if (_tapTimestamps.length > 6) {
      _tapTimestamps.removeAt(0);
    }
    if (_tapTimestamps.length >= 2) {
      var totalMs = 0;
      for (var i = 1; i < _tapTimestamps.length; i++) {
        totalMs +=
            _tapTimestamps[i].difference(_tapTimestamps[i - 1]).inMilliseconds;
      }
      final avgMs = totalMs / (_tapTimestamps.length - 1);
      if (avgMs > 0) {
        final tappedBpm = (60000.0 / avgMs).round().clamp(30, 260);
        _setBpm(tappedBpm);
      }
    }
  }

  void _toggleMetronome() {
    if (_metronomePlaying) {
      _stopMetronome();
    } else {
      _startMetronome();
    }
  }

  void _startMetronome() {
    _stopReferenceLoop();
    setState(() {
      _metronomePlaying = true;
      _currentBeatIndex = 0;
      _currentSubIndex = 0;
    });
    _fireCurrentMetronomeTick();
    _restartMetronomeTimer();
  }

  void _stopMetronome() {
    _metronomeTimer?.cancel();
    _metronomeTimer = null;
    if (mounted) {
      setState(() {
        _metronomePlaying = false;
        _currentBeatIndex = -1;
        _currentSubIndex = 0;
      });
    }
  }

  void _restartMetronomeTimer() {
    _metronomeTimer?.cancel();
    final subCount = _subdivision.clamp(1, 4);
    final intervalMicros =
        (60000000.0 / (_bpm.clamp(30, 260) * subCount)).round();

    _metronomeTimer = Timer.periodic(
      Duration(microseconds: intervalMicros),
      (_) {
        if (!mounted || !_metronomePlaying) return;
        setState(() {
          _currentSubIndex++;
          if (_currentSubIndex >= subCount) {
            _currentSubIndex = 0;
            _currentBeatIndex = (_currentBeatIndex + 1) % _beatStates.length;
          }
        });
        _fireCurrentMetronomeTick();
      },
    );
  }

  void _fireCurrentMetronomeTick() {
    if (_currentBeatIndex < 0 || _currentBeatIndex >= _beatStates.length) {
      return;
    }
    final beatState = _beatStates[_currentBeatIndex];
    if (_currentSubIndex == 0) {
      if (beatState == BeatAccentState.muted) return;
      _audio.playMetronomeTick(
        soundType: _soundType,
        isAccent: beatState == BeatAccentState.accent,
        isSubdivision: false,
        hapticsEnabled: _hapticsEnabled,
      );
    } else {
      if (beatState == BeatAccentState.muted) return;
      _audio.playMetronomeTick(
        soundType: _soundType,
        isAccent: false,
        isSubdivision: true,
        hapticsEnabled: false,
      );
    }
  }

  String _tempoItalianMarking(int bpm, AppLanguage lang) {
    if (lang == AppLanguage.sr) {
      if (bpm < 60) return 'Largo (Veoma sporo)';
      if (bpm < 76) return 'Adagio (Lagano / Balada)';
      if (bpm < 108) return 'Andante (Umeren korak)';
      if (bpm < 120) return 'Moderato (Srednji tempo)';
      if (bpm < 156) return 'Allegro (Brzo / Rock Groove)';
      if (bpm < 176) return 'Vivace (Živo i energično)';
      return 'Presto (Ekstremno brzo / Thrash)';
    } else {
      if (bpm < 60) return 'Largo (Very slow)';
      if (bpm < 76) return 'Adagio (Slow / Ballad)';
      if (bpm < 108) return 'Andante (Walking pace)';
      if (bpm < 120) return 'Moderato (Moderate tempo)';
      if (bpm < 156) return 'Allegro (Fast / Rock Groove)';
      if (bpm < 176) return 'Vivace (Lively & energetic)';
      return 'Presto (Extremely fast / Thrash)';
    }
  }

  // ===========================================================================
  // UI BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final i18n = I18nService.instance;
    final body = ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 40),
      children: [
        // 1. Preklopnik Štimer / Metronom
        _buildTopModeSwitcher(i18n),
        const SizedBox(height: 14),

        // 2. Ako je ekran otvoren za konkretnu pesmu, prikaži baner numere
        if (_activeSong != null) ...[
          _buildSongContextBanner(_activeSong!),
          const SizedBox(height: 14),
        ],

        // 3. Aktivni alat
        if (_activeTab == StudioToolTab.tuner)
          _buildTunerContent(context, i18n)
        else
          _buildMetronomeContent(context, i18n),
      ],
    );

    if (widget.embeddedInTab) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _activeTab == StudioToolTab.tuner
              ? '${i18n.tunerTitle} & ${i18n.metronomeTitle}'
              : '${i18n.metronomeTitle} & ${i18n.tunerTitle}',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ),
      body: body,
    );
  }

  Widget _buildTopModeSwitcher(I18nService i18n) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: RigColors.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RigColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildModeTabButton(
              selected: _activeTab == StudioToolTab.tuner,
              icon: LucideIcons.gauge,
              label: i18n.tunerTitle,
              badgeText: _selectedTuning.name,
              activeColor: RigColors.guitarCyan,
              onTap: () => setState(() => _activeTab = StudioToolTab.tuner),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _buildModeTabButton(
              selected: _activeTab == StudioToolTab.metronome,
              icon: LucideIcons.timer,
              label: i18n.metronomeTitle,
              badgeText: '$_bpm BPM ($_timeSignature)',
              activeColor: RigColors.amber,
              onTap: () => setState(() => _activeTab = StudioToolTab.metronome),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeTabButton({
    required bool selected,
    required IconData icon,
    required String label,
    required String badgeText,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? activeColor : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? activeColor : RigColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color:
                          selected ? RigColors.textPrimary : RigColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              badgeText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: selected ? activeColor : RigColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSongContextBanner(SongRigPreset song) {
    final i18n = I18nService.instance;
    final instName = song.sections.isNotEmpty
        ? song.sections.first.guitarSetup.gearName
        : (_selectedGarageInstrument?.fullName ?? _instrumentType.label(i18n.language));

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RigColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RigColors.amber.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: RigColors.amber.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  LucideIcons.music,
                  size: 16,
                  color: RigColors.amberLight,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      i18n.tunedForSong,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: RigColors.amberLight,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      song.artist.isNotEmpty
                          ? '${song.artist} — ${song.songTitle}'
                          : song.songTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: RigColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _applyInitialContext,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(
                  LucideIcons.rotateCcw,
                  size: 13,
                  color: RigColors.amberLight,
                ),
                label: const Text(
                  'Reset',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: RigColors.amberLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _buildSmallContextChip(
                LucideIcons.guitar,
                instName,
                RigColors.guitarCyan,
              ),
              _buildSmallContextChip(
                LucideIcons.slidersVertical,
                '${i18n.tuningLabel}: ${song.tuning}',
                RigColors.ledGreen,
              ),
              _buildSmallContextChip(
                LucideIcons.timer,
                'Tempo: ${song.tempoBpm} BPM (${song.timeSignature})',
                RigColors.amberLight,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallContextChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: RigColors.bgSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: RigColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // UI ZA ŠTIMER (TUNER)
  // ===========================================================================

  Widget _buildTunerContent(BuildContext context, I18nService i18n) {
    final garageGuitars = widget.userGear
        .where((g) => g.category == GearCategory.guitar)
        .toList();
    final tunings = tuningsForInstrument(_instrumentType);
    final pitch = _currentPitchDisplay();
    final activeStr = _lockedString ?? _selectedTuning.strings.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Izbor instrumenta iz korisnikove garaže (ako postoji) + opšti tipovi instrumenata
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: RigColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RigColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (garageGuitars.isNotEmpty) ...[
                Text(
                  i18n.instrumentFromGarage,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: RigColors.guitarCyan,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: garageGuitars.map((g) {
                      final isSelected = _selectedGarageInstrument?.id == g.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: isSelected,
                          showCheckmark: false,
                          selectedColor:
                              RigColors.guitarCyan.withValues(alpha: 0.22),
                          backgroundColor: RigColors.bgSurface,
                          side: BorderSide(
                            color: isSelected
                                ? RigColors.guitarCyan
                                : RigColors.border,
                          ),
                          onSelected: (_) => _selectInstrumentFromGarage(g),
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GearSilhouetteIcon(
                                id: g.id,
                                category: GearCategory.guitar,
                                size: 20,
                                showContainer: false,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                g.fullName,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? RigColors.guitarCyan
                                      : RigColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                i18n.instrumentTypeAndTuning,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: RigColors.textMuted,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: TunerInstrumentType.values.map((fam) {
                    final selected = _instrumentType == fam;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: RigColors.amber.withValues(alpha: 0.2),
                        backgroundColor: RigColors.bgSurface,
                        side: BorderSide(
                          color: selected ? RigColors.amber : RigColors.border,
                        ),
                        onSelected: (_) => _selectInstrumentFamily(fam),
                        label: Text(
                          fam.label(i18n.language),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w600,
                            color: selected
                                ? RigColors.amberLight
                                : RigColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),
              // Lista štimova za izabranu vrstu instrumenta
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: tunings.map((t) {
                    final selected = _selectedTuning.id == t.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: RigColors.amber,
                        backgroundColor: RigColors.bgSurface,
                        side: BorderSide(
                          color: selected ? RigColors.amber : RigColors.border,
                        ),
                        onSelected: (_) => _selectTuningPreset(t),
                        label: Text(
                          '${t.name} (${t.shortCode})',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? const Color(0xFF111318)
                                : RigColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Centralni Studijski Strobe / Igla Štimer (Gauge)
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          decoration: BoxDecoration(
            color: RigColors.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: RigColors.border),
          ),
          child: Column(
            children: [
              // Gornji red: Mikrofon Auto-Tuner vs Referentni ton + A4 = 440 Hz
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: FilledButton.tonalIcon(
                      onPressed: _toggleMicrophoneTuner,
                      style: FilledButton.styleFrom(
                        backgroundColor: _micListening
                            ? RigColors.ledGreen.withValues(alpha: 0.2)
                            : RigColors.bgSurface,
                        foregroundColor: _micListening
                            ? RigColors.ledGreen
                            : RigColors.textPrimary,
                        side: BorderSide(
                          color: _micListening
                              ? RigColors.ledGreen
                              : RigColors.border,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      icon: Icon(
                        _micListening ? LucideIcons.mic : LucideIcons.micOff,
                        size: 16,
                      ),
                      label: Text(
                        _micListening
                            ? 'Mikrofon AKTIVAN'
                            : i18n.micAutoTunerLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // A4 kalibracija (432 - 445 Hz)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: RigColors.bgSurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: RigColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: () => setState(() {
                            _a4CalibrationHz =
                                (_a4CalibrationHz - 1).clamp(432, 446);
                          }),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(LucideIcons.minus, size: 13),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() {
                            _a4CalibrationHz =
                                _a4CalibrationHz == 440 ? 432 : 440;
                          }),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              'A4 = $_a4CalibrationHz Hz',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: RigColors.amberLight,
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => setState(() {
                            _a4CalibrationHz =
                                (_a4CalibrationHz + 1).clamp(432, 446);
                          }),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(LucideIcons.plus, size: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_micPermissionDeniedOrUnavailable) ...[
                const SizedBox(height: 8),
                Text(
                  i18n.micUnavailableHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: RigColors.amberLight,
                  ),
                ),
              ],
              const SizedBox(height: 12),

              // Skala i igla štimera (fiksne dimenzije bez pomeranja elemenata)
              SizedBox(
                height: 185,
                width: double.infinity,
                child: CustomPaint(
                  painter: _TunerGaugePainter(
                    cents: pitch.cents,
                    isInTune: pitch.isInTune,
                    hasSignal: !_micListening || _detectedFrequencyHz > 25.0,
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 52),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 52,
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    pitch.noteName,
                                    style: TextStyle(
                                      fontSize: 48,
                                      fontWeight: FontWeight.w900,
                                      height: 1.0,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                      color: (_micListening &&
                                              _detectedFrequencyHz <= 25.0)
                                          ? RigColors.textPrimary
                                          : (pitch.isInTune
                                              ? RigColors.ledGreen
                                              : RigColors.textPrimary),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '${pitch.octave}',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                      color: RigColors.amberLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 18,
                            child: Center(
                              child: Text(
                                _micListening && _detectedFrequencyHz > 25.0
                                    ? '${pitch.detectedHz.toStringAsFixed(1)} Hz  •  ${i18n.language == AppLanguage.sr ? "Cilj" : "Target"} ${pitch.targetHz.toStringAsFixed(1)} Hz (${pitch.cents >= 0 ? "+" : ""}${pitch.cents.toStringAsFixed(0)} ct)'
                                    : i18n.targetStringNoteFreq(
                                        activeStr.stringNumber,
                                        activeStr.fullNote,
                                        activeStr.frequencyForA4(_a4CalibrationHz.toDouble()).toStringAsFixed(2),
                                      ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [
                                    FontFeature.tabularFigures(),
                                  ],
                                  color: RigColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Statusna traka fiksne visine (44px, uvek 1 red — nikad ne pomera elemente ispod)
              Builder(
                builder: (context) {
                  final isWaitingForMic =
                      _micListening && _detectedFrequencyHz <= 25.0;
                  final Color bannerBg = isWaitingForMic
                      ? RigColors.bgSurface
                      : (pitch.isInTune
                          ? RigColors.ledGreen.withValues(alpha: 0.16)
                          : RigColors.amber.withValues(alpha: 0.14));
                  final Color bannerBorder = isWaitingForMic
                      ? RigColors.guitarCyan.withValues(alpha: 0.45)
                      : (pitch.isInTune
                          ? RigColors.ledGreen.withValues(alpha: 0.5)
                          : RigColors.amber.withValues(alpha: 0.45));
                  final Color bannerFg = isWaitingForMic
                      ? RigColors.guitarCyan
                      : (pitch.isInTune
                          ? RigColors.ledGreen
                          : RigColors.amberLight);
                  final IconData bannerIcon = isWaitingForMic
                      ? LucideIcons.audioLines
                      : (pitch.isInTune
                          ? LucideIcons.circleCheck
                          : (pitch.isFlat
                              ? LucideIcons.arrowUpRight
                              : LucideIcons.arrowDownRight));
                  final String bannerText = isWaitingForMic
                      ? i18n.pluckStringHint
                      : (pitch.isInTune
                          ? i18n.inTuneLabel
                          : (pitch.isFlat
                              ? i18n.flatTightenLabel
                              : i18n.sharpLoosenLabel));

                  return Container(
                    width: double.infinity,
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: bannerBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: bannerBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          bannerIcon,
                          size: 16,
                          color: bannerFg,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            bannerText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: bannerFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              // Dugmad za zvučnu reprodukciju referentnog tona izabrane žice
              SizedBox(
                height: 44,
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _playSelectedStringReference,
                        style: FilledButton.styleFrom(
                          backgroundColor: RigColors.guitarCyan,
                          foregroundColor: const Color(0xFF111318),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          minimumSize: const Size.fromHeight(44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(LucideIcons.volume2, size: 17),
                        label: Text(
                          i18n.playStringNote(activeStr.stringNumber, activeStr.fullNote),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      selected: _repeatReferenceTone,
                      showCheckmark: false,
                      selectedColor: RigColors.amber.withValues(alpha: 0.22),
                      backgroundColor: RigColors.bgSurface,
                      side: BorderSide(
                        color: _repeatReferenceTone
                            ? RigColors.amber
                            : RigColors.border,
                      ),
                      onSelected: _toggleRepeatReferenceLoop,
                      avatar: Icon(
                        LucideIcons.repeat,
                        size: 14,
                        color: _repeatReferenceTone
                            ? RigColors.amberLight
                            : RigColors.textSecondary,
                      ),
                      label: Text(
                        'Loop',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _repeatReferenceTone
                              ? RigColors.amberLight
                              : RigColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3. Interaktivni prikaz svih žica instrumenta
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: RigColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RigColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      i18n.instrumentStringsTitle(_selectedTuning.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: RigColors.amberLight,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        i18n.language == AppLanguage.sr ? 'Hromatski' : 'Chromatic',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: RigColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Switch(
                        value: _chromaticMode,
                        activeThumbColor: RigColors.guitarCyan,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        onChanged: (v) => setState(() => _chromaticMode = v),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _selectedTuning.description(i18n.language),
                style: const TextStyle(
                  fontSize: 12,
                  color: RigColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              for (final str in _selectedTuning.strings) ...[
                _buildStringRowCard(str, i18n),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStringRowCard(TuningStringSpec str, I18nService i18n) {
    final isSelected = _lockedString?.stringNumber == str.stringNumber;
    final isMarkedTuned = _tunedStrings.contains(str.stringNumber);
    final hz = str.frequencyForA4(_a4CalibrationHz.toDouble());

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _selectAndPlayString(str),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? RigColors.guitarCyan.withValues(alpha: 0.14)
              : RigColors.bgSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? RigColors.guitarCyan
                : (isMarkedTuned
                    ? RigColors.ledGreen.withValues(alpha: 0.5)
                    : RigColors.border),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? RigColors.guitarCyan
                    : RigColors.bgElevated,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                i18n.stringBadge(str.stringNumber),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: isSelected
                      ? const Color(0xFF111318)
                      : RigColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        str.fullNote,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: RigColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${hz.toStringAsFixed(2)} Hz',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: RigColors.amberLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    str.stringNumber == _selectedTuning.strings.first.stringNumber
                        ? i18n.thickestBassString
                        : (str.stringNumber == 1
                            ? i18n.thinnestString
                            : i18n.stringNumberHint(str.stringNumber)),
                    style: const TextStyle(
                      fontSize: 11,
                      color: RigColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _selectAndPlayString(str),
              tooltip: i18n.playStringNote(str.stringNumber, str.fullNote),
              icon: Icon(
                LucideIcons.volume2,
                size: 18,
                color:
                    isSelected ? RigColors.guitarCyan : RigColors.textSecondary,
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  if (isMarkedTuned) {
                    _tunedStrings.remove(str.stringNumber);
                  } else {
                    _tunedStrings.add(str.stringNumber);
                  }
                });
              },
              tooltip: i18n.markStringTunedTooltip,
              icon: Icon(
                isMarkedTuned ? LucideIcons.circleCheck : LucideIcons.circle,
                size: 19,
                color:
                    isMarkedTuned ? RigColors.ledGreen : RigColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // UI ZA METRONOM (METRONOME)
  // ===========================================================================

  Widget _buildMetronomeContent(BuildContext context, I18nService i18n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Vizuelni sekvencer udaraca u taktu (Beat LED Pads)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: RigColors.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: RigColors.border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      i18n.visualBeatTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: RigColors.amberLight,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _timeSignature,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: RigColors.guitarCyan,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: List.generate(_beatStates.length, (idx) {
                  final state = _beatStates[idx];
                  final isCurrent = _metronomePlaying && _currentBeatIndex == idx;
                  final baseColor = switch (state) {
                    BeatAccentState.accent => RigColors.amber,
                    BeatAccentState.normal => RigColors.guitarCyan,
                    BeatAccentState.muted => RigColors.textMuted,
                  };

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: idx == _beatStates.length - 1 ? 0 : 6,
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _beatStates[idx] = state.next;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 90),
                          height: 62,
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? baseColor.withValues(alpha: 0.42)
                                : baseColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isCurrent
                                  ? baseColor
                                  : baseColor.withValues(alpha: 0.45),
                              width: isCurrent ? 2.2 : 1.2,
                            ),
                            boxShadow: isCurrent
                                ? [
                                    BoxShadow(
                                      color: baseColor.withValues(alpha: 0.45),
                                      blurRadius: 12,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${idx + 1}',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: isCurrent
                                      ? Colors.white
                                      : RigColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                switch (state) {
                                  BeatAccentState.accent => 'ACC',
                                  BeatAccentState.normal => 'BEAT',
                                  BeatAccentState.muted => 'MUTE',
                                },
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: baseColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 18),

              // Glavni BPM prikaz
              Text(
                '$_bpm',
                style: const TextStyle(
                  fontSize: 58,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                  color: RigColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'BPM  •  ${_tempoItalianMarking(_bpm, i18n.language)}',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: RigColors.amberLight,
                ),
              ),
              const SizedBox(height: 12),

              // Kontrole za promenu BPM-a (-5, -1, Slider, +1, +5)
              Row(
                children: [
                  _buildBpmStepBtn('-5', () => _setBpm(_bpm - 5)),
                  const SizedBox(width: 6),
                  _buildBpmStepBtn('-1', () => _setBpm(_bpm - 1)),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: RigColors.amber,
                        inactiveTrackColor: RigColors.bgSurface,
                        thumbColor: RigColors.amberLight,
                      ),
                      child: Slider(
                        value: _bpm.toDouble(),
                        min: 30,
                        max: 260,
                        onChanged: (v) => _setBpm(v.round()),
                      ),
                    ),
                  ),
                  _buildBpmStepBtn('+1', () => _setBpm(_bpm + 1)),
                  const SizedBox(width: 6),
                  _buildBpmStepBtn('+5', () => _setBpm(_bpm + 5)),
                ],
              ),

              // Brzina vežbanja (Practice Speed Trainer: 75%, 85%, 90%, 100%)
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: [
                  Text(
                    i18n.speedTrainerLabel,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: RigColors.textSecondary,
                    ),
                  ),
                  for (final pct in [75, 85, 90, 100])
                    ChoiceChip(
                      selected: _speedPercent == pct,
                      showCheckmark: false,
                      selectedColor: RigColors.amber,
                      backgroundColor: RigColors.bgSurface,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => _applyPracticeSpeedPercent(pct),
                      label: Text(
                        '$pct%',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: _speedPercent == pct
                              ? const Color(0xFF111318)
                              : RigColors.textPrimary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // Glavna dugmad: START/STOP i TAP TEMPO
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: SizedBox(
                      height: 50,
                      child: FilledButton.icon(
                        onPressed: _toggleMetronome,
                        style: FilledButton.styleFrom(
                          backgroundColor: _metronomePlaying
                              ? RigColors.pedalCrimson
                              : RigColors.amber,
                          foregroundColor: _metronomePlaying
                              ? Colors.white
                              : const Color(0xFF111318),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: Icon(
                          _metronomePlaying
                              ? LucideIcons.square
                              : LucideIcons.play,
                          size: 18,
                        ),
                        label: Text(
                          _metronomePlaying
                              ? i18n.stopMetronomeLabel
                              : i18n.startMetronomeLabel,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: _handleTapTempo,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: RigColors.amberLight,
                          side: const BorderSide(color: RigColors.amber),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(LucideIcons.hand, size: 16),
                        label: Text(
                          i18n.tapTempoLabel,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Takt (Time Signature), Podela (Subdivision) i Zvuk
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: RigColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RigColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                i18n.timeSignatureTitle,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: RigColors.textMuted,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _kTimeSignatures.map((sig) {
                  final selected = _timeSignature == sig;
                  return ChoiceChip(
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: RigColors.amber,
                    backgroundColor: RigColors.bgSurface,
                    onSelected: (_) => _setTimeSignature(sig),
                    label: Text(
                      sig,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? const Color(0xFF111318)
                            : RigColors.textPrimary,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Text(
                i18n.language == AppLanguage.sr
                    ? 'PODELA UDARCA (SUBDIVISION)'
                    : 'SUBDIVISION',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: RigColors.textMuted,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  (
                    sub: 1,
                    label: i18n.language == AppLanguage.sr
                        ? '♩ Četvrtine (1x)'
                        : '♩ Quarter (1x)'
                  ),
                  (
                    sub: 2,
                    label: i18n.language == AppLanguage.sr
                        ? '♫ Osmine (2x)'
                        : '♫ 8ths (2x)'
                  ),
                  (
                    sub: 3,
                    label: i18n.language == AppLanguage.sr
                        ? '3 Triole (3x)'
                        : '3 Triplets (3x)'
                  ),
                  (
                    sub: 4,
                    label: i18n.language == AppLanguage.sr
                        ? '♬ Šesnaestine (4x)'
                        : '♬ 16ths (4x)'
                  ),
                ].map((item) {
                  final selected = _subdivision == item.sub;
                  return ChoiceChip(
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: RigColors.guitarCyan.withValues(alpha: 0.22),
                    backgroundColor: RigColors.bgSurface,
                    side: BorderSide(
                      color:
                          selected ? RigColors.guitarCyan : RigColors.border,
                    ),
                    onSelected: (_) {
                      setState(() => _subdivision = item.sub);
                      if (_metronomePlaying) _restartMetronomeTimer();
                    },
                    label: Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? RigColors.guitarCyan
                            : RigColors.textPrimary,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Text(
                i18n.metronomeSoundAndHaptics,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: RigColors.textMuted,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MetronomeSoundType.values.map((s) {
                  final selected = _soundType == s;
                  return ChoiceChip(
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: RigColors.amber.withValues(alpha: 0.2),
                    backgroundColor: RigColors.bgSurface,
                    side: BorderSide(
                      color: selected ? RigColors.amber : RigColors.border,
                    ),
                    onSelected: (_) => setState(() => _soundType = s),
                    label: Text(
                      s.label(i18n.language),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? RigColors.amberLight
                            : RigColors.textPrimary,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      i18n.hapticPulseLabel,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: RigColors.textPrimary,
                      ),
                    ),
                  ),
                  Switch(
                    value: _hapticsEnabled,
                    activeThumbColor: RigColors.amber,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onChanged: (v) => setState(() => _hapticsEnabled = v),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3. Brzi izbor tempa iz sačuvanih ili poznatih pesama
        _buildQuickSongTemposCard(i18n),
      ],
    );
  }

  Widget _buildBpmStepBtn(String label, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: RigColors.bgSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: RigColors.border),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: RigColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickSongTemposCard(I18nService i18n) {
    final quickTempos = <({String title, int bpm, String meter, SongRigPreset? preset})>[
      for (final p in widget.savedPresets.take(6))
        (
          title: p.songTitle,
          bpm: p.tempoBpm,
          meter: p.timeSignature,
          preset: p,
        ),
      (title: 'Comfortably Numb', bpm: 63, meter: '4/4', preset: null),
      (title: 'Slow Dancing (Mayer)', bpm: 67, meter: '6/8', preset: null),
      (title: 'Nothing Else Matters', bpm: 69, meter: '6/8', preset: null),
      (title: 'Back in Black', bpm: 94, meter: '4/4', preset: null),
      (title: 'Smells Like Teen Spirit', bpm: 117, meter: '4/4', preset: null),
      (title: 'Enter Sandman', bpm: 123, meter: '4/4', preset: null),
      (title: 'Sweet Child O\' Mine', bpm: 125, meter: '4/4', preset: null),
      (title: 'Sultans of Swing', bpm: 148, meter: '4/4', preset: null),
      (title: 'Master of Puppets', bpm: 212, meter: '4/4', preset: null),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RigColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RigColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            i18n.quickTempoSuggestions,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: RigColors.amberLight,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: quickTempos.map((item) {
              final active =
                  _bpm == item.bpm && _timeSignature == item.meter;
              return ActionChip(
                backgroundColor: active
                    ? RigColors.amber.withValues(alpha: 0.2)
                    : RigColors.bgSurface,
                side: BorderSide(
                  color: active ? RigColors.amber : RigColors.border,
                ),
                onPressed: () {
                  setState(() {
                    if (item.preset != null) {
                      _activeSong = item.preset;
                    }
                    _songBaseBpm = item.bpm;
                    _speedPercent = 100;
                  });
                  _setTimeSignature(item.meter);
                  _setBpm(item.bpm, updateSpeedPercent: false);
                },
                label: Text(
                  '${item.title} • ${item.bpm} BPM (${item.meter})',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: active ? RigColors.amberLight : RigColors.textPrimary,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// CustomPainter koji iscrtava studijsku polukružnu skalu štimera (-50 do +50 centi)
/// sa LED podeocima i iglom.
class _TunerGaugePainter extends CustomPainter {
  _TunerGaugePainter({
    required this.cents,
    required this.isInTune,
    required this.hasSignal,
  });

  final double cents;
  final bool isInTune;
  final bool hasSignal;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.86);
    final radius = math.min(size.width * 0.44, size.height * 0.76);

    // Pozadinski luk skale
    final arcBgPaint = Paint()
      ..color = RigColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 1.12,
      math.pi * 0.76,
      false,
      arcBgPaint,
    );

    // Centralna zelena zona (-4 do +4 centa)
    final greenZonePaint = Paint()
      ..color = RigColors.ledGreen.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 1.46,
      math.pi * 0.08,
      false,
      greenZonePaint,
    );

    // Podeoci (-50 do +50 centi, na svakih 5 centi)
    for (var c = -50; c <= 50; c += 5) {
      final norm = c / 50.0; // -1.0 .. +1.0
      final angle = -math.pi / 2 + norm * (math.pi * 0.38);
      final isMajor = c % 10 == 0;
      final isCenter = c == 0;

      final outer = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final inner = Offset(
        center.dx +
            (radius - (isCenter ? 18 : (isMajor ? 13 : 8))) * math.cos(angle),
        center.dy +
            (radius - (isCenter ? 18 : (isMajor ? 13 : 8))) * math.sin(angle),
      );

      final tickPaint = Paint()
        ..color = isCenter
            ? RigColors.ledGreen
            : (isMajor ? RigColors.textSecondary : RigColors.textMuted)
        ..strokeWidth = isCenter ? 3.0 : (isMajor ? 2.0 : 1.2)
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(inner, outer, tickPaint);
    }

    if (!hasSignal) return;

    // Igla štimera
    final clamped = cents.clamp(-50.0, 50.0);
    final needleAngle = -math.pi / 2 + (clamped / 50.0) * (math.pi * 0.38);
    final needleColor = isInTune ? RigColors.ledGreen : RigColors.amberLight;

    final needleTip = Offset(
      center.dx + (radius - 6) * math.cos(needleAngle),
      center.dy + (radius - 6) * math.sin(needleAngle),
    );

    final glowPaint = Paint()
      ..color = needleColor.withValues(alpha: 0.28)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, needleTip, glowPaint);

    final needlePaint = Paint()
      ..color = needleColor
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, needleTip, needlePaint);

    // Centralna osovina igle
    canvas.drawCircle(
      center,
      7,
      Paint()..color = needleColor,
    );
    canvas.drawCircle(
      center,
      3.5,
      Paint()..color = RigColors.bgCard,
    );
  }

  @override
  bool shouldRepaint(covariant _TunerGaugePainter oldDelegate) {
    return oldDelegate.cents != cents ||
        oldDelegate.isInTune != isInTune ||
        oldDelegate.hasSignal != hasSignal;
  }
}
