import '../services/i18n_service.dart';

enum GearCategory {
  guitar,
  amp,
  pedal;

  String label(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.en:
        switch (this) {
          case GearCategory.guitar:
            return 'Guitar';
          case GearCategory.amp:
            return 'Amplifier';
          case GearCategory.pedal:
            return 'Pedal';
        }
      case AppLanguage.de:
        switch (this) {
          case GearCategory.guitar:
            return 'Gitarre';
          case GearCategory.amp:
            return 'Verstärker';
          case GearCategory.pedal:
            return 'Pedal';
        }
      case AppLanguage.fr:
        switch (this) {
          case GearCategory.guitar:
            return 'Guitare';
          case GearCategory.amp:
            return 'Amplificateur';
          case GearCategory.pedal:
            return 'Pédale';
        }
      case AppLanguage.es:
        switch (this) {
          case GearCategory.guitar:
            return 'Guitarra';
          case GearCategory.amp:
            return 'Amplificador';
          case GearCategory.pedal:
            return 'Pedal';
        }
      case AppLanguage.sr:
        return labelSr;
    }
  }

  String get labelSr {
    switch (this) {
      case GearCategory.guitar:
        return 'Gitara';
      case GearCategory.amp:
        return 'Pojačalo';
      case GearCategory.pedal:
        return 'Pedala';
    }
  }

  String get pluralSr {
    switch (this) {
      case GearCategory.guitar:
        return 'Gitare';
      case GearCategory.amp:
        return 'Pojačala';
      case GearCategory.pedal:
        return 'Pedale';
    }
  }
}

enum ControlType {
  knob,
  selector,
  switchToggle,
}

/// Specifikacija jedne kontrole na uređaju (npr. "Gain" potenciometar 0–10 ili "Pickup" 5-polni prekidač).
class GearControlSpec {
  const GearControlSpec({
    required this.id,
    required this.label,
    this.type = ControlType.knob,
    this.min = 0,
    this.max = 10,
    this.options = const [],
  });

  final String id;
  final String label;
  final ControlType type;
  final double min;
  final double max;
  final List<String> options;

  String localizedLabel(AppLanguage lang) =>
      I18nService.instance.localizeControlLabel(label, lang);

  List<String> localizedOptions(AppLanguage lang) =>
      options.map((o) => I18nService.instance.localizeControlOption(o, lang)).toList();

  GearControlSpec copyWith({
    String? id,
    String? label,
    ControlType? type,
    double? min,
    double? max,
    List<String>? options,
  }) {
    return GearControlSpec(
      id: id ?? this.id,
      label: label ?? this.label,
      type: type ?? this.type,
      min: min ?? this.min,
      max: max ?? this.max,
      options: options ?? this.options,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'type': type.name,
        'min': min,
        'max': max,
        'options': options,
      };

  factory GearControlSpec.fromJson(Map<String, dynamic> json) {
    return GearControlSpec(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      type: ControlType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ControlType.knob,
      ),
      min: (json['min'] as num?)?.toDouble() ?? 0,
      max: (json['max'] as num?)?.toDouble() ?? 10,
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}

/// Komad opreme u kolekciji korisnika ili katalogu.
class GearItem {
  const GearItem({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.subType,
    required this.controls,
    this.description = '',
    this.isCustom = false,
    this.isEnabled = true,
    this.unavailableNote = '',
  });

  final String id;
  final String name;
  final String brand;
  final GearCategory category;
  /// Podtip: npr. "SSS Strat", "HH Humbucker", "Tube Combo", "Overdrive", "Delay"...
  final String subType;
  final List<GearControlSpec> controls;
  final String description;
  final bool isCustom;
  /// Da li je oprema trenutno dostupna za slanje u upitima za predlog tona.
  final bool isEnabled;
  /// Opciona korisnička napomena kada je oprema privremeno isključena (npr. "Na popravci").
  final String unavailableNote;

  String get fullName => brand.isEmpty ? name : '$brand $name';

  String localizedName(AppLanguage lang) =>
      I18nService.instance.localizeGearName(name, lang);

  String localizedFullName(AppLanguage lang) {
    final lName = localizedName(lang);
    return brand.isEmpty ? lName : '$brand $lName';
  }

  String localizedSubType(AppLanguage lang) =>
      I18nService.instance.localizeSubType(subType, lang);

  String localizedDescription(AppLanguage lang) =>
      I18nService.instance.localizeDescription(description, lang);

  GearItem copyWith({
    String? id,
    String? name,
    String? brand,
    GearCategory? category,
    String? subType,
    List<GearControlSpec>? controls,
    String? description,
    bool? isCustom,
    bool? isEnabled,
    String? unavailableNote,
  }) {
    return GearItem(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      subType: subType ?? this.subType,
      controls: controls ?? this.controls,
      description: description ?? this.description,
      isCustom: isCustom ?? this.isCustom,
      isEnabled: isEnabled ?? this.isEnabled,
      unavailableNote: unavailableNote ?? this.unavailableNote,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brand': brand,
        'category': category.name,
        'subType': subType,
        'controls': controls.map((c) => c.toJson()).toList(),
        'description': description,
        'isCustom': isCustom,
        'isEnabled': isEnabled,
        'unavailableNote': unavailableNote,
      };

  factory GearItem.fromJson(Map<String, dynamic> json) {
    return GearItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      category: GearCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => GearCategory.pedal,
      ),
      subType: json['subType'] as String? ?? '',
      controls: (json['controls'] as List<dynamic>?)
              ?.map((e) => GearControlSpec.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      description: json['description'] as String? ?? '',
      isCustom: json['isCustom'] as bool? ?? false,
      isEnabled: json['isEnabled'] as bool? ?? true,
      unavailableNote: json['unavailableNote'] as String? ?? '',
    );
  }
}
