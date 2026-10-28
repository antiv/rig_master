import 'gear_item.dart';

enum SignalPlacement {
  guitar,
  frontOfAmp,
  amp,
  fxLoop;

  String get labelSr {
    switch (this) {
      case SignalPlacement.guitar:
        return 'Gitara';
      case SignalPlacement.frontOfAmp:
        return 'Ispred pojačala (Input)';
      case SignalPlacement.amp:
        return 'Pojačalo';
      case SignalPlacement.fxLoop:
        return 'FX Loop';
    }
  }
}

/// Konkretna vrednost jednog potenciometra ili prekidača za zadati deo pesme.
class ControlSetting {
  const ControlSetting({
    required this.controlId,
    required this.label,
    required this.type,
    this.numericValue = 5.0,
    this.selectedOption = '',
  });

  final String controlId;
  final String label;
  final ControlType type;
  /// Vrednost od 0.0 do 10.0 za potenciometre (knobs).
  final double numericValue;
  /// Tekstualna vrednost za selektore i prekidače (npr. "Bridge (Poz. 1)", "Crunch", "On").
  final String selectedOption;

  Map<String, dynamic> toJson() => {
        'controlId': controlId,
        'label': label,
        'type': type.name,
        'numericValue': numericValue,
        'selectedOption': selectedOption,
      };

  factory ControlSetting.fromJson(Map<String, dynamic> json) {
    return ControlSetting(
      controlId: json['controlId'] as String? ?? '',
      label: json['label'] as String? ?? '',
      type: ControlType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ControlType.knob,
      ),
      numericValue:
          ((json['numericValue'] as num?)?.toDouble() ?? 5.0).clamp(0.0, 10.0),
      selectedOption: json['selectedOption'] as String? ?? '',
    );
  }
}

/// Podešavanje jednog uređaja (gitare, pojačala ili pedale) u okviru jedne sekcije pesme.
class GearSetup {
  const GearSetup({
    required this.gearId,
    required this.gearName,
    required this.category,
    required this.subType,
    required this.settings,
    this.isActive = true,
    this.placement = SignalPlacement.frontOfAmp,
    this.tip = '',
  });

  final String gearId;
  final String gearName;
  final GearCategory category;
  final String subType;
  final List<ControlSetting> settings;
  /// Da li je pedala uključena (ON) u ovoj sekciji pesme ili ugašena (Bypassed).
  final bool isActive;
  final SignalPlacement placement;
  final String tip;

  Map<String, dynamic> toJson() => {
        'gearId': gearId,
        'gearName': gearName,
        'category': category.name,
        'subType': subType,
        'settings': settings.map((s) => s.toJson()).toList(),
        'isActive': isActive,
        'placement': placement.name,
        'tip': tip,
      };

  factory GearSetup.fromJson(Map<String, dynamic> json) {
    return GearSetup(
      gearId: json['gearId'] as String? ?? '',
      gearName: json['gearName'] as String? ?? '',
      category: GearCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => GearCategory.pedal,
      ),
      subType: json['subType'] as String? ?? '',
      settings: (json['settings'] as List<dynamic>?)
              ?.map((e) => ControlSetting.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      isActive: json['isActive'] as bool? ?? true,
      placement: SignalPlacement.values.firstWhere(
        (e) => e.name == json['placement'],
        orElse: () => SignalPlacement.frontOfAmp,
      ),
      tip: json['tip'] as String? ?? '',
    );
  }
}

/// Podešavanje celog riga za jednu sekciju pesme (npr. "Clean / Uvod", "Ritam", "Solo").
class SongSectionPreset {
  const SongSectionPreset({
    required this.sectionName,
    required this.description,
    required this.guitarSetup,
    required this.ampSetup,
    this.pedalSetups = const [],
  });

  final String sectionName;
  final String description;
  final GearSetup guitarSetup;
  final GearSetup ampSetup;
  final List<GearSetup> pedalSetups;

  Map<String, dynamic> toJson() => {
        'sectionName': sectionName,
        'description': description,
        'guitarSetup': guitarSetup.toJson(),
        'ampSetup': ampSetup.toJson(),
        'pedalSetups': pedalSetups.map((p) => p.toJson()).toList(),
      };

  factory SongSectionPreset.fromJson(Map<String, dynamic> json) {
    return SongSectionPreset(
      sectionName: json['sectionName'] as String? ?? 'Glavni ton',
      description: json['description'] as String? ?? '',
      guitarSetup: GearSetup.fromJson(
        (json['guitarSetup'] as Map<String, dynamic>?) ?? const {},
      ),
      ampSetup: GearSetup.fromJson(
        (json['ampSetup'] as Map<String, dynamic>?) ?? const {},
      ),
      pedalSetups: (json['pedalSetups'] as List<dynamic>?)
              ?.map((e) => GearSetup.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

/// Kompletan preset za jednu pesmu ili željeni ton.
class SongRigPreset {
  const SongRigPreset({
    required this.id,
    required this.songTitle,
    required this.artist,
    required this.genreOrVibe,
    required this.tuning,
    required this.whyThisGear,
    required this.playingTips,
    required this.signalChain,
    required this.sections,
    required this.createdAt,
    this.isAiGenerated = true,
    this.isFavorite = false,
  });

  final String id;
  final String songTitle;
  final String artist;
  final String genreOrVibe;
  final String tuning;
  final String whyThisGear;
  final String playingTips;
  final List<String> signalChain;
  final List<SongSectionPreset> sections;
  final DateTime createdAt;
  final bool isAiGenerated;
  final bool isFavorite;

  SongRigPreset copyWith({bool? isFavorite}) {
    return SongRigPreset(
      id: id,
      songTitle: songTitle,
      artist: artist,
      genreOrVibe: genreOrVibe,
      tuning: tuning,
      whyThisGear: whyThisGear,
      playingTips: playingTips,
      signalChain: signalChain,
      sections: sections,
      createdAt: createdAt,
      isAiGenerated: isAiGenerated,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'songTitle': songTitle,
        'artist': artist,
        'genreOrVibe': genreOrVibe,
        'tuning': tuning,
        'whyThisGear': whyThisGear,
        'playingTips': playingTips,
        'signalChain': signalChain,
        'sections': sections.map((s) => s.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'isAiGenerated': isAiGenerated,
        'isFavorite': isFavorite,
      };

  factory SongRigPreset.fromJson(Map<String, dynamic> json) {
    return SongRigPreset(
      id: json['id'] as String? ?? '',
      songTitle: json['songTitle'] as String? ?? '',
      artist: json['artist'] as String? ?? '',
      genreOrVibe: json['genreOrVibe'] as String? ?? '',
      tuning: json['tuning'] as String? ?? 'E Standard (EADGBE)',
      whyThisGear: json['whyThisGear'] as String? ?? '',
      playingTips: json['playingTips'] as String? ?? '',
      signalChain: (json['signalChain'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      sections: (json['sections'] as List<dynamic>?)
              ?.map((e) => SongSectionPreset.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      isAiGenerated: json['isAiGenerated'] as bool? ?? true,
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }
}
