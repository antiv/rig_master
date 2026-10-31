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

  String get fullName => brand.isEmpty ? name : '$brand $name';

  GearItem copyWith({
    String? id,
    String? name,
    String? brand,
    GearCategory? category,
    String? subType,
    List<GearControlSpec>? controls,
    String? description,
    bool? isCustom,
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
    );
  }
}
