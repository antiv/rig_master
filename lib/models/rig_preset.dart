import '../services/i18n_service.dart';
import 'gear_item.dart';

enum SignalPlacement {
  guitar,
  frontOfAmp,
  amp,
  fxLoop;

  String label(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.en:
        switch (this) {
          case SignalPlacement.guitar:
            return 'Guitar';
          case SignalPlacement.frontOfAmp:
            return 'Front of Amp (Input)';
          case SignalPlacement.amp:
            return 'Amplifier';
          case SignalPlacement.fxLoop:
            return 'FX Loop';
        }
      case AppLanguage.de:
        switch (this) {
          case SignalPlacement.guitar:
            return 'Gitarre';
          case SignalPlacement.frontOfAmp:
            return 'Vor dem Amp (Input)';
          case SignalPlacement.amp:
            return 'Verstärker';
          case SignalPlacement.fxLoop:
            return 'FX-Loop';
        }
      case AppLanguage.fr:
        switch (this) {
          case SignalPlacement.guitar:
            return 'Guitare';
          case SignalPlacement.frontOfAmp:
            return 'Façade ampli (Input)';
          case SignalPlacement.amp:
            return 'Amplificateur';
          case SignalPlacement.fxLoop:
            return 'Boucle d\'effets';
        }
      case AppLanguage.es:
        switch (this) {
          case SignalPlacement.guitar:
            return 'Guitarra';
          case SignalPlacement.frontOfAmp:
            return 'Frente al ampli (Input)';
          case SignalPlacement.amp:
            return 'Amplificador';
          case SignalPlacement.fxLoop:
            return 'Bucle de efectos';
        }
      case AppLanguage.sr:
        return labelSr;
    }
  }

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

/// Akustični kontekst i režim glasnoće u kom gitarista svira.
enum PlayingEnvironment {
  bedroom,
  stageBand,
  studioHeadphones;

  String shortLabel(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.en:
        switch (this) {
          case PlayingEnvironment.bedroom:
            return 'Bedroom (Quiet)';
          case PlayingEnvironment.stageBand:
            return 'Stage / Band (Loud)';
          case PlayingEnvironment.studioHeadphones:
            return 'Studio Headphones';
        }
      case AppLanguage.de:
        switch (this) {
          case PlayingEnvironment.bedroom:
            return 'Schlafzimmer (Leise)';
          case PlayingEnvironment.stageBand:
            return 'Bühne / Band (Laut)';
          case PlayingEnvironment.studioHeadphones:
            return 'Kopfhörer / Studio';
        }
      case AppLanguage.fr:
        switch (this) {
          case PlayingEnvironment.bedroom:
            return 'Chambre (Calme)';
          case PlayingEnvironment.stageBand:
            return 'Scène / Groupe (Fort)';
          case PlayingEnvironment.studioHeadphones:
            return 'Casque / Studio';
        }
      case AppLanguage.es:
        switch (this) {
          case PlayingEnvironment.bedroom:
            return 'Habitación (Silencioso)';
          case PlayingEnvironment.stageBand:
            return 'Escenario / Banda';
          case PlayingEnvironment.studioHeadphones:
            return 'Auriculares / Estudio';
        }
      case AppLanguage.sr:
        return shortLabelSr;
    }
  }

  String get shortLabelSr {
    switch (this) {
      case PlayingEnvironment.bedroom:
        return 'Soba (Tiho)';
      case PlayingEnvironment.stageBand:
        return 'Bina / Bend';
      case PlayingEnvironment.studioHeadphones:
        return 'Slušalice / Studio';
    }
  }

  String get fullTitleSr {
    switch (this) {
      case PlayingEnvironment.bedroom:
        return 'Sobno vežbanje (Tiho)';
      case PlayingEnvironment.stageBand:
        return 'Proba sa bendom / Bina (Glasno)';
      case PlayingEnvironment.studioHeadphones:
        return 'Slušalice / Studijski monitoring';
    }
  }

  String get acousticGuideSr {
    switch (this) {
      case PlayingEnvironment.bedroom:
        return 'Sobna glasnoća: Niži Master Volume (ili atenuator na 0.5W), veći oslonac na preamp/pedale za saturaciju i prilagođen EQ prema Fletcher-Munson krivoj kako ton ne bi bio tanak na maloj glasnoći.';
      case PlayingEnvironment.stageBand:
        return 'Bina / Bend: Viši Master Volume za prirodnu kompresiju izlaznog stepena (50W/100W), pojačani srednji tonovi (Mid 6.5–8.0), blago niži Gain i kontrolisan bas kako se gitara ne bi sudarala sa bas gitarom i bubnjem.';
      case PlayingEnvironment.studioHeadphones:
        return 'Slušalice / Studio: Izbalansiran studijski EQ, umeren Presence i Treble kako bi se izbegao zamor ušiju, uz izraženiju prostornu sliku (Delay i Reverb).';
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

  String localizedLabel(AppLanguage lang) =>
      I18nService.instance.localizeControlLabel(label, lang);

  String localizedSelectedOption(AppLanguage lang) =>
      I18nService.instance.localizeControlOption(selectedOption, lang);

  ControlSetting copyWith({
    double? numericValue,
    String? selectedOption,
  }) =>
      ControlSetting(
        controlId: controlId,
        label: label,
        type: type,
        numericValue: (numericValue ?? this.numericValue).clamp(0.0, 10.0),
        selectedOption: selectedOption ?? this.selectedOption,
      );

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

  String localizedSubType(AppLanguage lang) =>
      I18nService.instance.localizeSubType(subType, lang);

  String localizedGearName(AppLanguage lang) =>
      I18nService.instance.localizeGearName(gearName, lang);

  GearSetup copyWith({
    List<ControlSetting>? settings,
    bool? isActive,
    SignalPlacement? placement,
    String? tip,
  }) =>
      GearSetup(
        gearId: gearId,
        gearName: gearName,
        category: category,
        subType: subType,
        settings: settings ?? this.settings,
        isActive: isActive ?? this.isActive,
        placement: placement ?? this.placement,
        tip: tip ?? this.tip,
      );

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

  SongSectionPreset copyWith({
    GearSetup? guitarSetup,
    GearSetup? ampSetup,
    List<GearSetup>? pedalSetups,
  }) =>
      SongSectionPreset(
        sectionName: sectionName,
        description: description,
        guitarSetup: guitarSetup ?? this.guitarSetup,
        ampSetup: ampSetup ?? this.ampSetup,
        pedalSetups: pedalSetups ?? this.pedalSetups,
      );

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
    this.tempoBpm = 120,
    this.timeSignature = '4/4',
    this.playingEnvironment = PlayingEnvironment.bedroom,
    this.gainStagingStrategy = '',
    this.isAiGenerated = true,
    this.aiProvider = 'Lokalni Algoritam',
    this.isFavorite = false,
    this.userNotes = '',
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

  /// Preporučeni tempo numere u udarcima u minuti (BPM, 30–260).
  final int tempoBpm;

  /// Takt numere (npr. "4/4", "3/4", "6/8", "12/8").
  final String timeSignature;
  final PlayingEnvironment playingEnvironment;
  final String gainStagingStrategy;
  final bool isAiGenerated;
  final String aiProvider;
  final bool isFavorite;

  /// Lične beleške korisnika za ovaj preset (npr. kapodaster, štim, savet za probu).
  final String userNotes;

  /// Deterministički određuje autentični tempo (BPM) i takt za poznate pesme ili žanrove.
  static ({int bpm, String timeSignature}) inferTempoAndMeter({
    required String songTitle,
    String artist = '',
    String genreOrVibe = '',
  }) {
    final q = '$songTitle $artist $genreOrVibe'.toLowerCase();

    if (q.contains('comfortably numb')) return (bpm: 63, timeSignature: '4/4');
    if (q.contains('shine on')) return (bpm: 68, timeSignature: '6/8');
    if (q.contains('nothing else matters')) return (bpm: 69, timeSignature: '6/8');
    if (q.contains('master of puppets') || q.contains('puppets')) {
      return (bpm: 212, timeSignature: '4/4');
    }
    if (q.contains('enter sandman') || q.contains('sandman')) {
      return (bpm: 123, timeSignature: '4/4');
    }
    if (q.contains('sad but true')) return (bpm: 89, timeSignature: '4/4');
    if (q.contains('sultans of swing') || q.contains('sultans')) {
      return (bpm: 148, timeSignature: '4/4');
    }
    if (q.contains('teen spirit')) return (bpm: 117, timeSignature: '4/4');
    if (q.contains('come as you are')) return (bpm: 120, timeSignature: '4/4');
    if (q.contains('back in black')) return (bpm: 94, timeSignature: '4/4');
    if (q.contains('highway to hell')) return (bpm: 116, timeSignature: '4/4');
    if (q.contains('thunderstruck')) return (bpm: 134, timeSignature: '4/4');
    if (q.contains('little wing')) return (bpm: 70, timeSignature: '4/4');
    if (q.contains('voodoo child')) return (bpm: 88, timeSignature: '4/4');
    if (q.contains('slow dancing')) return (bpm: 67, timeSignature: '6/8');
    if (q.contains('gravity')) return (bpm: 62, timeSignature: '6/8');
    if (q.contains('sweet child')) return (bpm: 125, timeSignature: '4/4');
    if (q.contains('welcome to the jungle')) return (bpm: 123, timeSignature: '4/4');
    if (q.contains('paradise city')) return (bpm: 100, timeSignature: '4/4');
    if (q.contains('wonderwall')) return (bpm: 87, timeSignature: '4/4');
    if (q.contains('tears in heaven')) return (bpm: 79, timeSignature: '4/4');
    if (q.contains('riptide')) return (bpm: 102, timeSignature: '4/4');
    if (q.contains('californication')) return (bpm: 96, timeSignature: '4/4');
    if (q.contains('under the bridge')) return (bpm: 84, timeSignature: '4/4');
    if (q.contains('snow')) return (bpm: 105, timeSignature: '4/4');
    if (q.contains('smoke on the water')) return (bpm: 114, timeSignature: '4/4');
    if (q.contains('paranoid')) return (bpm: 163, timeSignature: '4/4');
    if (q.contains('iron man')) return (bpm: 76, timeSignature: '4/4');
    if (q.contains('hotel california')) return (bpm: 75, timeSignature: '4/4');
    if (q.contains('stairway to heaven')) return (bpm: 82, timeSignature: '4/4');
    if (q.contains('kashmir')) return (bpm: 80, timeSignature: '4/4');
    if (q.contains('romance') || q.contains('anonimo') || q.contains('valcer') || q.contains('waltz')) {
      return (bpm: 84, timeSignature: '3/4');
    }
    if (q.contains('asturias')) return (bpm: 136, timeSignature: '3/4');
    if (q.contains('thrash') || q.contains('speed metal')) {
      return (bpm: 168, timeSignature: '4/4');
    }
    if (q.contains('metal')) return (bpm: 132, timeSignature: '4/4');
    if (q.contains('blues') || q.contains('ballad') || q.contains('balada') || q.contains('ambient')) {
      return (bpm: 78, timeSignature: '4/4');
    }
    if (q.contains('funk') || q.contains('groove')) {
      return (bpm: 108, timeSignature: '4/4');
    }
    if (q.contains('punk') || q.contains('grunge')) {
      return (bpm: 138, timeSignature: '4/4');
    }

    return (bpm: 118, timeSignature: '4/4');
  }

  SongRigPreset copyWith({
    bool? isFavorite,
    PlayingEnvironment? playingEnvironment,
    int? tempoBpm,
    String? timeSignature,
    List<SongSectionPreset>? sections,
    String? userNotes,
  }) {
    return SongRigPreset(
      id: id,
      songTitle: songTitle,
      artist: artist,
      genreOrVibe: genreOrVibe,
      tuning: tuning,
      whyThisGear: whyThisGear,
      playingTips: playingTips,
      signalChain: signalChain,
      sections: sections ?? this.sections,
      createdAt: createdAt,
      tempoBpm: tempoBpm ?? this.tempoBpm,
      timeSignature: timeSignature ?? this.timeSignature,
      playingEnvironment: playingEnvironment ?? this.playingEnvironment,
      gainStagingStrategy: gainStagingStrategy,
      isAiGenerated: isAiGenerated,
      aiProvider: aiProvider,
      isFavorite: isFavorite ?? this.isFavorite,
      userNotes: userNotes ?? this.userNotes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'songTitle': songTitle,
        'artist': artist,
        'genreOrVibe': genreOrVibe,
        'tuning': tuning,
        'tempoBpm': tempoBpm,
        'timeSignature': timeSignature,
        'whyThisGear': whyThisGear,
        'playingTips': playingTips,
        'signalChain': signalChain,
        'sections': sections.map((s) => s.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'playingEnvironment': playingEnvironment.name,
        'gainStagingStrategy': gainStagingStrategy,
        'isAiGenerated': isAiGenerated,
        'aiProvider': aiProvider,
        'isFavorite': isFavorite,
        'userNotes': userNotes,
      };

  factory SongRigPreset.fromJson(Map<String, dynamic> json) {
    final isAi = json['isAiGenerated'] as bool? ?? true;
    final title = json['songTitle'] as String? ?? '';
    final artist = json['artist'] as String? ?? '';
    final genre = json['genreOrVibe'] as String? ?? '';
    final inferred = inferTempoAndMeter(
      songTitle: title,
      artist: artist,
      genreOrVibe: genre,
    );
    final rawBpm = (json['tempoBpm'] as num?)?.round();
    final bpm = (rawBpm != null && rawBpm >= 30 && rawBpm <= 260)
        ? rawBpm
        : inferred.bpm;
    final rawMeter = (json['timeSignature'] as String?)?.trim() ?? '';
    final meter = rawMeter.isNotEmpty ? rawMeter : inferred.timeSignature;

    return SongRigPreset(
      id: json['id'] as String? ?? '',
      songTitle: title,
      artist: artist,
      genreOrVibe: genre,
      tuning: json['tuning'] as String? ?? 'E Standard (EADGBE)',
      tempoBpm: bpm,
      timeSignature: meter,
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
      playingEnvironment: PlayingEnvironment.values.firstWhere(
        (e) => e.name == json['playingEnvironment'],
        orElse: () => PlayingEnvironment.bedroom,
      ),
      gainStagingStrategy: json['gainStagingStrategy'] as String? ?? '',
      isAiGenerated: isAi,
      aiProvider: json['aiProvider'] as String? ??
          (isAi ? 'AI + Rig Match' : 'Lokalni Algoritam'),
      isFavorite: json['isFavorite'] as bool? ?? false,
      userNotes: json['userNotes'] as String? ?? '',
    );
  }

  /// Formatira ceo preset u čitljiv tekst spreman za kopiranje i deljenje (WhatsApp, Notes, bend).
  String formatShareableText([AppLanguage? lang]) {
    final targetLang = lang ?? I18nService.instance.language;
    final buf = StringBuffer();

    final titleLine = artist.trim().isNotEmpty
        ? '$artist — $songTitle'
        : songTitle;
    buf.writeln('🎸 $titleLine');
    buf.writeln(
      '🎵 $tuning  |  $tempoBpm BPM ($timeSignature)  |  ${playingEnvironment.shortLabel(targetLang)}',
    );

    if (signalChain.isNotEmpty) {
      buf.writeln('');
      buf.writeln('🔗 ${signalChain.join(' → ')}');
    }

    String formatVal(ControlSetting s) {
      if (s.type == ControlType.knob) {
        final v = s.numericValue;
        final formatted = v == v.roundToDouble()
            ? v.toStringAsFixed(0)
            : v.toStringAsFixed(1);
        return '${s.localizedLabel(targetLang)}: $formatted';
      }
      final opt = s.localizedSelectedOption(targetLang);
      return '${s.localizedLabel(targetLang)}: $opt';
    }

    String formatGear(GearSetup setup, {String prefix = ''}) {
      final name = setup.localizedGearName(targetLang);
      if (!setup.isActive) {
        return '$prefix$name [BYPASS]';
      }
      final vals = setup.settings.map(formatVal).join(', ');
      return vals.isNotEmpty ? '$prefix$name — $vals' : '$prefix$name';
    }

    for (final section in sections) {
      buf.writeln('');
      buf.writeln('▸ ${section.sectionName}');
      buf.writeln('  • ${formatGear(section.guitarSetup)}');
      buf.writeln('  • ${formatGear(section.ampSetup)}');
      for (final pedal in section.pedalSetups) {
        final loc = pedal.placement == SignalPlacement.fxLoop ? '[FX Loop] ' : '';
        buf.writeln('  • ${formatGear(pedal, prefix: loc)}');
      }
    }

    if (userNotes.trim().isNotEmpty) {
      buf.writeln('');
      buf.writeln('📝 ${userNotes.trim()}');
    }

    buf.writeln('');
    buf.write('— Dialed with RigMaster (https://antonijevic.rs)');
    return buf.toString();
  }
}
