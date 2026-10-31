import 'dart:math' as math;

import '../services/i18n_service.dart';
import 'gear_item.dart';

/// Kategorija žičanog instrumenta za štimer.
enum TunerInstrumentType {
  guitar6,
  bass4,
  bass5,
  ukulele;

  String label(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.en:
        switch (this) {
          case TunerInstrumentType.guitar6:
            return 'Guitar (6 strings)';
          case TunerInstrumentType.bass4:
            return 'Bass guitar (4 strings)';
          case TunerInstrumentType.bass5:
            return 'Bass guitar (5 strings)';
          case TunerInstrumentType.ukulele:
            return 'Ukulele (4 strings)';
        }
      case AppLanguage.de:
        switch (this) {
          case TunerInstrumentType.guitar6:
            return 'Gitarre (6 Saiten)';
          case TunerInstrumentType.bass4:
            return 'Bassgitarre (4 Saiten)';
          case TunerInstrumentType.bass5:
            return 'Bassgitarre (5 Saiten)';
          case TunerInstrumentType.ukulele:
            return 'Ukulele (4 Saiten)';
        }
      case AppLanguage.fr:
        switch (this) {
          case TunerInstrumentType.guitar6:
            return 'Guitare (6 cordes)';
          case TunerInstrumentType.bass4:
            return 'Basse (4 cordes)';
          case TunerInstrumentType.bass5:
            return 'Basse (5 cordes)';
          case TunerInstrumentType.ukulele:
            return 'Ukulélé (4 cordes)';
        }
      case AppLanguage.es:
        switch (this) {
          case TunerInstrumentType.guitar6:
            return 'Guitarra (6 cuerdas)';
          case TunerInstrumentType.bass4:
            return 'Bajo (4 cuerdas)';
          case TunerInstrumentType.bass5:
            return 'Bajo (5 cuerdas)';
          case TunerInstrumentType.ukulele:
            return 'Ukelele (4 cuerdas)';
        }
      case AppLanguage.sr:
        return labelSr;
    }
  }

  String get labelSr {
    switch (this) {
      case TunerInstrumentType.guitar6:
        return 'Gitara (6 žica)';
      case TunerInstrumentType.bass4:
        return 'Bas gitara (4 žice)';
      case TunerInstrumentType.bass5:
        return 'Bas gitara (5 žica)';
      case TunerInstrumentType.ukulele:
        return 'Ukulele (4 žice)';
    }
  }

  String get subtitleSr {
    switch (this) {
      case TunerInstrumentType.guitar6:
        return 'Električna, akustična ili klasična gitara';
      case TunerInstrumentType.bass4:
        return 'Standardni 4-žičani Precision / Jazz bas';
      case TunerInstrumentType.bass5:
        return '5-žičani bas sa dubokom B0 žicom';
      case TunerInstrumentType.ukulele:
        return 'Soprano, Concert, Tenor ili Baritone';
    }
  }

  String get silhouetteId {
    switch (this) {
      case TunerInstrumentType.guitar6:
        return 'el_guitar';
      case TunerInstrumentType.bass4:
        return 'bass_guitar';
      case TunerInstrumentType.bass5:
        return 'bass_modern';
      case TunerInstrumentType.ukulele:
        return 'ukulele_inst';
    }
  }
}

/// Specifikacija pojedinačne žice u štimu.
class TuningStringSpec {
  const TuningStringSpec({
    required this.stringNumber,
    required this.note,
    required this.octave,
    required this.frequency440,
    this.gaugeHint = '',
  });

  /// Broj žice (npr. 6 = najdeblja žica, 1 = najtanja žica).
  final int stringNumber;
  final String note;
  final int octave;

  /// Frekvencija u Hz pri standardnoj kalibraciji A4 = 440.0 Hz.
  final double frequency440;
  final String gaugeHint;

  String get fullNote => '$note$octave';

  /// Preračunava ciljanu frekvenciju za proizvoljnu A4 kalibraciju (npr. 432 Hz – 445 Hz).
  double frequencyForA4(double a4Hz) => frequency440 * (a4Hz / 440.0);
}

/// Kompletan štim za odabrani instrument.
class TuningPreset {
  const TuningPreset({
    required this.id,
    required this.name,
    required this.shortCode,
    required this.instrumentType,
    required this.strings,
    required this.descriptionSr,
  });

  final String id;
  final String name;
  final String shortCode;
  final TunerInstrumentType instrumentType;

  /// Žice poređane od najdeblje (npr. 6. žica E2) do najtanje (1. žica E4).
  final List<TuningStringSpec> strings;
  final String descriptionSr;

  String get notesSummary => strings.map((s) => s.note).join(' ');

  String description(AppLanguage lang) {
    if (lang == AppLanguage.sr) return descriptionSr;
    switch (id) {
      case 'gtr_e_standard':
        return 'Standard tuning for electric, acoustic, and classical guitar.';
      case 'gtr_drop_d':
        return '6th string tuned down one whole step to D2 (Rock, Grunge, Metal).';
      case 'gtr_eb_standard':
        return 'All strings tuned down a half step (Hendrix, SRV, Guns N\' Roses).';
      case 'gtr_d_standard':
        return 'All strings tuned down a full step (Sad But True, Ghost).';
      case 'gtr_drop_c':
        return 'Drop D down a full step (C G C F A D) for heavy modern metal.';
      case 'gtr_open_g':
        return 'Open G chord tuning for slide blues and Rolling Stones riffs.';
      case 'gtr_open_d':
        return 'Open D chord tuning for acoustic fingerstyle and slide guitar.';
      case 'gtr_dadgad':
        return 'Iconic Celtic modal tuning (Led Zeppelin - Kashmir).';
      case 'bass_e_standard':
        return 'Standard tuning for 4-string bass guitar.';
      case 'bass_drop_d':
        return '4th string on bass tuned down to D1 (36.71 Hz).';
      case 'bass_eb_standard':
        return 'Bass guitar tuned down a half step.';
      case 'bass_5_b_standard':
        return 'Standard tuning for 5-string bass guitar with low B0 string.';
      case 'uke_c_standard':
        return 'Standard G4-C4-E4-A4 tuning for Soprano, Concert, and Tenor ukulele.';
      case 'uke_low_g':
        return 'Ukulele tuning with low 4th string G3 for wider melodic range.';
      case 'uke_baritone_d':
        return 'Baritone ukulele tuning (same as top 4 guitar strings).';
      default:
        return descriptionSr;
    }
  }
}

/// Rezultat poređenja izmerene frekvencije sa ciljanim tonom.
class PitchMatchResult {
  const PitchMatchResult({
    required this.detectedHz,
    required this.targetHz,
    required this.noteName,
    required this.octave,
    required this.cents,
    this.matchedString,
  });

  final double detectedHz;
  final double targetHz;
  final String noteName;
  final int octave;

  /// Odstupanje u centima (-50.0 do +50.0; 0 = savršeno naštimovano).
  final double cents;
  final TuningStringSpec? matchedString;

  bool get isInTune => cents.abs() <= 4.0;
  bool get isFlat => cents < -4.0;
  bool get isSharp => cents > 4.0;
}

const List<TuningPreset> kBuiltInTuningPresets = [
  // ================= GITARA (6 ŽICA: ELEKTRIČNA, AKUSTIČNA, KLASIČNA) =================
  TuningPreset(
    id: 'gtr_e_standard',
    name: 'E Standard',
    shortCode: 'E A D G B E',
    instrumentType: TunerInstrumentType.guitar6,
    descriptionSr: 'Standardni štim za električnu, akustičnu i klasičnu gitaru.',
    strings: [
      TuningStringSpec(stringNumber: 6, note: 'E', octave: 2, frequency440: 82.41),
      TuningStringSpec(stringNumber: 5, note: 'A', octave: 2, frequency440: 110.00),
      TuningStringSpec(stringNumber: 4, note: 'D', octave: 3, frequency440: 146.83),
      TuningStringSpec(stringNumber: 3, note: 'G', octave: 3, frequency440: 196.00),
      TuningStringSpec(stringNumber: 2, note: 'B', octave: 3, frequency440: 246.94),
      TuningStringSpec(stringNumber: 1, note: 'E', octave: 4, frequency440: 329.63),
    ],
  ),
  TuningPreset(
    id: 'gtr_drop_d',
    name: 'Drop D',
    shortCode: 'D A D G B E',
    instrumentType: TunerInstrumentType.guitar6,
    descriptionSr: '6. žica spuštena za ceo stepen na D2 (Rock, Grunge, Metal, Akustični fingerstyle).',
    strings: [
      TuningStringSpec(stringNumber: 6, note: 'D', octave: 2, frequency440: 73.42),
      TuningStringSpec(stringNumber: 5, note: 'A', octave: 2, frequency440: 110.00),
      TuningStringSpec(stringNumber: 4, note: 'D', octave: 3, frequency440: 146.83),
      TuningStringSpec(stringNumber: 3, note: 'G', octave: 3, frequency440: 196.00),
      TuningStringSpec(stringNumber: 2, note: 'B', octave: 3, frequency440: 246.94),
      TuningStringSpec(stringNumber: 1, note: 'E', octave: 4, frequency440: 329.63),
    ],
  ),
  TuningPreset(
    id: 'gtr_eb_standard',
    name: 'Eb Standard (Half-Step Down)',
    shortCode: 'Eb Ab Db Gb Bb Eb',
    instrumentType: TunerInstrumentType.guitar6,
    descriptionSr: 'Sve žice spuštene za pola stepena (Hendrix, SRV, Guns N\' Roses, Nirvana).',
    strings: [
      TuningStringSpec(stringNumber: 6, note: 'Eb', octave: 2, frequency440: 77.78),
      TuningStringSpec(stringNumber: 5, note: 'Ab', octave: 2, frequency440: 103.83),
      TuningStringSpec(stringNumber: 4, note: 'Db', octave: 3, frequency440: 138.59),
      TuningStringSpec(stringNumber: 3, note: 'Gb', octave: 3, frequency440: 185.00),
      TuningStringSpec(stringNumber: 2, note: 'Bb', octave: 3, frequency440: 233.08),
      TuningStringSpec(stringNumber: 1, note: 'Eb', octave: 4, frequency440: 311.13),
    ],
  ),
  TuningPreset(
    id: 'gtr_d_standard',
    name: 'D Standard (Whole-Step Down)',
    shortCode: 'D G C F A D',
    instrumentType: TunerInstrumentType.guitar6,
    descriptionSr: 'Sve žice spuštene za ceo stepen (Sad But True, Death, Ghost, Elliott Smith).',
    strings: [
      TuningStringSpec(stringNumber: 6, note: 'D', octave: 2, frequency440: 73.42),
      TuningStringSpec(stringNumber: 5, note: 'G', octave: 2, frequency440: 98.00),
      TuningStringSpec(stringNumber: 4, note: 'C', octave: 3, frequency440: 130.81),
      TuningStringSpec(stringNumber: 3, note: 'F', octave: 3, frequency440: 174.61),
      TuningStringSpec(stringNumber: 2, note: 'A', octave: 3, frequency440: 220.00),
      TuningStringSpec(stringNumber: 1, note: 'D', octave: 4, frequency440: 293.66),
    ],
  ),
  TuningPreset(
    id: 'gtr_drop_c',
    name: 'Drop C',
    shortCode: 'C G C F A D',
    instrumentType: TunerInstrumentType.guitar6,
    descriptionSr: 'Duboki moderni rock/metal štim (System of a Down, Deftones, Bullet For My Valentine).',
    strings: [
      TuningStringSpec(stringNumber: 6, note: 'C', octave: 2, frequency440: 65.41),
      TuningStringSpec(stringNumber: 5, note: 'G', octave: 2, frequency440: 98.00),
      TuningStringSpec(stringNumber: 4, note: 'C', octave: 3, frequency440: 130.81),
      TuningStringSpec(stringNumber: 3, note: 'F', octave: 3, frequency440: 174.61),
      TuningStringSpec(stringNumber: 2, note: 'A', octave: 3, frequency440: 220.00),
      TuningStringSpec(stringNumber: 1, note: 'D', octave: 4, frequency440: 293.66),
    ],
  ),
  TuningPreset(
    id: 'gtr_open_g',
    name: 'Open G',
    shortCode: 'D G D G B D',
    instrumentType: TunerInstrumentType.guitar6,
    descriptionSr: 'Otvoreni G akord za slide blues i Keith Richards (Rolling Stones) rifove.',
    strings: [
      TuningStringSpec(stringNumber: 6, note: 'D', octave: 2, frequency440: 73.42),
      TuningStringSpec(stringNumber: 5, note: 'G', octave: 2, frequency440: 98.00),
      TuningStringSpec(stringNumber: 4, note: 'D', octave: 3, frequency440: 146.83),
      TuningStringSpec(stringNumber: 3, note: 'G', octave: 3, frequency440: 196.00),
      TuningStringSpec(stringNumber: 2, note: 'B', octave: 3, frequency440: 246.94),
      TuningStringSpec(stringNumber: 1, note: 'D', octave: 4, frequency440: 293.66),
    ],
  ),
  TuningPreset(
    id: 'gtr_open_d',
    name: 'Open D',
    shortCode: 'D A D F# A D',
    instrumentType: TunerInstrumentType.guitar6,
    descriptionSr: 'Otvoreni D akord za akustični fingerstyle i slide gitaru.',
    strings: [
      TuningStringSpec(stringNumber: 6, note: 'D', octave: 2, frequency440: 73.42),
      TuningStringSpec(stringNumber: 5, note: 'A', octave: 2, frequency440: 110.00),
      TuningStringSpec(stringNumber: 4, note: 'D', octave: 3, frequency440: 146.83),
      TuningStringSpec(stringNumber: 3, note: 'F#', octave: 3, frequency440: 185.00),
      TuningStringSpec(stringNumber: 2, note: 'A', octave: 3, frequency440: 220.00),
      TuningStringSpec(stringNumber: 1, note: 'D', octave: 4, frequency440: 293.66),
    ],
  ),
  TuningPreset(
    id: 'gtr_dadgad',
    name: 'DADGAD (Modal / Kashmir)',
    shortCode: 'D A D G A D',
    instrumentType: TunerInstrumentType.guitar6,
    descriptionSr: 'Kultni modalni štim za Led Zeppelin (Kashmir), keltsku i akustičnu muziku.',
    strings: [
      TuningStringSpec(stringNumber: 6, note: 'D', octave: 2, frequency440: 73.42),
      TuningStringSpec(stringNumber: 5, note: 'A', octave: 2, frequency440: 110.00),
      TuningStringSpec(stringNumber: 4, note: 'D', octave: 3, frequency440: 146.83),
      TuningStringSpec(stringNumber: 3, note: 'G', octave: 3, frequency440: 196.00),
      TuningStringSpec(stringNumber: 2, note: 'A', octave: 3, frequency440: 220.00),
      TuningStringSpec(stringNumber: 1, note: 'D', octave: 4, frequency440: 293.66),
    ],
  ),

  // ================= BAS GITARA (4 I 5 ŽICA) =================
  TuningPreset(
    id: 'bass_4_standard',
    name: 'Bas E Standard (4 žice)',
    shortCode: 'E A D G',
    instrumentType: TunerInstrumentType.bass4,
    descriptionSr: 'Standardni štim za 4-žičanu bas gitaru.',
    strings: [
      TuningStringSpec(stringNumber: 4, note: 'E', octave: 1, frequency440: 41.20),
      TuningStringSpec(stringNumber: 3, note: 'A', octave: 1, frequency440: 55.00),
      TuningStringSpec(stringNumber: 2, note: 'D', octave: 2, frequency440: 73.42),
      TuningStringSpec(stringNumber: 1, note: 'G', octave: 2, frequency440: 98.00),
    ],
  ),
  TuningPreset(
    id: 'bass_4_drop_d',
    name: 'Bas Drop D (4 žice)',
    shortCode: 'D A D G',
    instrumentType: TunerInstrumentType.bass4,
    descriptionSr: '4. žica na basu spuštena na D1 (36.71 Hz).',
    strings: [
      TuningStringSpec(stringNumber: 4, note: 'D', octave: 1, frequency440: 36.71),
      TuningStringSpec(stringNumber: 3, note: 'A', octave: 1, frequency440: 55.00),
      TuningStringSpec(stringNumber: 2, note: 'D', octave: 2, frequency440: 73.42),
      TuningStringSpec(stringNumber: 1, note: 'G', octave: 2, frequency440: 98.00),
    ],
  ),
  TuningPreset(
    id: 'bass_4_eb',
    name: 'Bas Eb Standard (Half-Step Down)',
    shortCode: 'Eb Ab Db Gb',
    instrumentType: TunerInstrumentType.bass4,
    descriptionSr: 'Bas gitara spuštena za pola stepena.',
    strings: [
      TuningStringSpec(stringNumber: 4, note: 'Eb', octave: 1, frequency440: 38.89),
      TuningStringSpec(stringNumber: 3, note: 'Ab', octave: 1, frequency440: 51.91),
      TuningStringSpec(stringNumber: 2, note: 'Db', octave: 2, frequency440: 69.30),
      TuningStringSpec(stringNumber: 1, note: 'Gb', octave: 2, frequency440: 92.50),
    ],
  ),
  TuningPreset(
    id: 'bass_5_standard',
    name: 'Bas B Standard (5 žica)',
    shortCode: 'B E A D G',
    instrumentType: TunerInstrumentType.bass5,
    descriptionSr: 'Standardni štim za 5-žičanu bas gitaru sa niskom B0 žicom.',
    strings: [
      TuningStringSpec(stringNumber: 5, note: 'B', octave: 0, frequency440: 30.87),
      TuningStringSpec(stringNumber: 4, note: 'E', octave: 1, frequency440: 41.20),
      TuningStringSpec(stringNumber: 3, note: 'A', octave: 1, frequency440: 55.00),
      TuningStringSpec(stringNumber: 2, note: 'D', octave: 2, frequency440: 73.42),
      TuningStringSpec(stringNumber: 1, note: 'G', octave: 2, frequency440: 98.00),
    ],
  ),

  // ================= UKULELE (4 ŽICE) =================
  TuningPreset(
    id: 'uke_standard_gcea',
    name: 'Ukulele Standard (High G)',
    shortCode: 'G C E A',
    instrumentType: TunerInstrumentType.ukulele,
    descriptionSr: 'Standardni G4-C4-E4-A4 štim za Soprano, Concert i Tenor ukulele.',
    strings: [
      TuningStringSpec(stringNumber: 4, note: 'G', octave: 4, frequency440: 392.00),
      TuningStringSpec(stringNumber: 3, note: 'C', octave: 4, frequency440: 261.63),
      TuningStringSpec(stringNumber: 2, note: 'E', octave: 4, frequency440: 329.63),
      TuningStringSpec(stringNumber: 1, note: 'A', octave: 4, frequency440: 440.00),
    ],
  ),
  TuningPreset(
    id: 'uke_low_g',
    name: 'Ukulele Low G',
    shortCode: 'G3 C E A',
    instrumentType: TunerInstrumentType.ukulele,
    descriptionSr: 'Ukulele štim sa dubokom 4. žicom G3 (za solo i širi melodijski opseg).',
    strings: [
      TuningStringSpec(stringNumber: 4, note: 'G', octave: 3, frequency440: 196.00),
      TuningStringSpec(stringNumber: 3, note: 'C', octave: 4, frequency440: 261.63),
      TuningStringSpec(stringNumber: 2, note: 'E', octave: 4, frequency440: 329.63),
      TuningStringSpec(stringNumber: 1, note: 'A', octave: 4, frequency440: 440.00),
    ],
  ),
  TuningPreset(
    id: 'uke_baritone',
    name: 'Ukulele Baritone (DGBE)',
    shortCode: 'D G B E',
    instrumentType: TunerInstrumentType.ukulele,
    descriptionSr: 'Bariton ukulele štim (kao prve 4 žice standardne gitare).',
    strings: [
      TuningStringSpec(stringNumber: 4, note: 'D', octave: 3, frequency440: 146.83),
      TuningStringSpec(stringNumber: 3, note: 'G', octave: 3, frequency440: 196.00),
      TuningStringSpec(stringNumber: 2, note: 'B', octave: 3, frequency440: 246.94),
      TuningStringSpec(stringNumber: 1, note: 'E', octave: 4, frequency440: 329.63),
    ],
  ),
];

List<TuningPreset> tuningsForInstrument(TunerInstrumentType type) =>
    kBuiltInTuningPresets.where((t) => t.instrumentType == type).toList();

/// Prepoznaje vrstu instrumenta za štimer na osnovu izabranog komada opreme ili naziva štima.
TunerInstrumentType resolveInstrumentTypeForGear({
  GearItem? gear,
  String? gearName,
  String? gearSubType,
  String? songTuning,
}) {
  final combined = [
    gear?.id ?? '',
    gear?.name ?? '',
    gear?.subType ?? '',
    gearName ?? '',
    gearSubType ?? '',
    songTuning ?? '',
  ].join(' ').toLowerCase();

  if (combined.contains('ukulele') ||
      combined.contains('uke') ||
      combined.contains('gcea')) {
    return TunerInstrumentType.ukulele;
  }

  if (combined.contains('5-string') ||
      combined.contains('5 žica') ||
      combined.contains('beadg')) {
    return TunerInstrumentType.bass5;
  }

  if (combined.contains('bass') ||
      combined.contains('bas gitara') ||
      combined.contains('precision') ||
      combined.contains('jazz bass') ||
      combined.contains('stingray') ||
      combined.contains('eadg)')) {
    return TunerInstrumentType.bass4;
  }

  return TunerInstrumentType.guitar6;
}

/// Automatski bira najprikladniji `TuningPreset` za zadatu pesmu i/ili instrument.
TuningPreset resolveTuningPreset({
  String? songTuning,
  GearItem? gear,
  String? gearName,
  String? gearSubType,
}) {
  final instType = resolveInstrumentTypeForGear(
    gear: gear,
    gearName: gearName,
    gearSubType: gearSubType,
    songTuning: songTuning,
  );
  final t = (songTuning ?? '').toLowerCase();

  if (instType == TunerInstrumentType.ukulele) {
    if (t.contains('bariton') || t.contains('dgbe')) {
      return kBuiltInTuningPresets.firstWhere((p) => p.id == 'uke_baritone');
    }
    if (t.contains('low g')) {
      return kBuiltInTuningPresets.firstWhere((p) => p.id == 'uke_low_g');
    }
    return kBuiltInTuningPresets.firstWhere((p) => p.id == 'uke_standard_gcea');
  }

  if (instType == TunerInstrumentType.bass5) {
    return kBuiltInTuningPresets.firstWhere((p) => p.id == 'bass_5_standard');
  }

  if (instType == TunerInstrumentType.bass4) {
    if (t.contains('drop d') || t.contains('dadg')) {
      return kBuiltInTuningPresets.firstWhere((p) => p.id == 'bass_4_drop_d');
    }
    if (t.contains('eb') || t.contains('half') || t.contains('d#')) {
      return kBuiltInTuningPresets.firstWhere((p) => p.id == 'bass_4_eb');
    }
    return kBuiltInTuningPresets.firstWhere((p) => p.id == 'bass_4_standard');
  }

  // Gitara (6 žica)
  if (t.contains('dadgad')) {
    return kBuiltInTuningPresets.firstWhere((p) => p.id == 'gtr_dadgad');
  }
  if (t.contains('open g') || t.contains('dgdgbd')) {
    return kBuiltInTuningPresets.firstWhere((p) => p.id == 'gtr_open_g');
  }
  if (t.contains('open d') || t.contains('dadf#ad')) {
    return kBuiltInTuningPresets.firstWhere((p) => p.id == 'gtr_open_d');
  }
  if (t.contains('drop c') || t.contains('cgcfad')) {
    return kBuiltInTuningPresets.firstWhere((p) => p.id == 'gtr_drop_c');
  }
  if (t.contains('drop d') || t.contains('dadgbe')) {
    return kBuiltInTuningPresets.firstWhere((p) => p.id == 'gtr_drop_d');
  }
  if (t.contains('d standard') || t.contains('dgcfad') || t.contains('whole')) {
    return kBuiltInTuningPresets.firstWhere((p) => p.id == 'gtr_d_standard');
  }
  if (t.contains('eb') ||
      t.contains('d#') ||
      t.contains('half-step') ||
      t.contains('half step') ||
      t.contains('pola stepena')) {
    return kBuiltInTuningPresets.firstWhere((p) => p.id == 'gtr_eb_standard');
  }

  return kBuiltInTuningPresets.firstWhere((p) => p.id == 'gtr_e_standard');
}

const List<String> _kChromaticNoteNames = [
  'C',
  'C#',
  'D',
  'Eb',
  'E',
  'F',
  'F#',
  'G',
  'Ab',
  'A',
  'Bb',
  'B',
];

/// Hromatska analiza bilo koje izmerene frekvencije u Hz.
PitchMatchResult analyzeChromaticPitch(
  double detectedHz, {
  double a4Hz = 440.0,
}) {
  if (detectedHz <= 20.0) {
    return PitchMatchResult(
      detectedHz: 0,
      targetHz: a4Hz,
      noteName: '—',
      octave: 4,
      cents: 0,
    );
  }
  final midiFloat = 69.0 + 12.0 * (math.log(detectedHz / a4Hz) / math.ln2);
  final nearestMidi = midiFloat.round();
  final cents = ((midiFloat - nearestMidi) * 100.0).clamp(-50.0, 50.0);
  final targetHz = a4Hz * math.pow(2.0, (nearestMidi - 69) / 12.0);
  final noteIdx = ((nearestMidi % 12) + 12) % 12;
  final octave = (nearestMidi ~/ 12) - 1;

  return PitchMatchResult(
    detectedHz: detectedHz,
    targetHz: targetHz,
    noteName: _kChromaticNoteNames[noteIdx],
    octave: octave,
    cents: cents,
  );
}

/// Analizira izmerenu frekvenciju u odnosu na odabrani štim (ili zaključanu pojedinačnu žicu).
PitchMatchResult analyzePresetPitch(
  double detectedHz,
  TuningPreset preset, {
  TuningStringSpec? lockedString,
  double a4Hz = 440.0,
}) {
  final targetString = lockedString ??
      preset.strings.reduce((best, candidate) {
        final bestCents = (1200.0 *
                (math.log(detectedHz / best.frequencyForA4(a4Hz)) / math.ln2))
            .abs();
        final candCents = (1200.0 *
                (math.log(detectedHz / candidate.frequencyForA4(a4Hz)) /
                    math.ln2))
            .abs();
        return candCents < bestCents ? candidate : best;
      });

  final targetHz = targetString.frequencyForA4(a4Hz);
  final rawCents = 1200.0 * (math.log(detectedHz / targetHz) / math.ln2);
  final clampedCents = rawCents.clamp(-50.0, 50.0);

  return PitchMatchResult(
    detectedHz: detectedHz,
    targetHz: targetHz,
    noteName: targetString.note,
    octave: targetString.octave,
    cents: clampedCents,
    matchedString: targetString,
  );
}
