import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rig_master/constants/gear_catalog.dart';
import 'package:rig_master/models/gear_item.dart';
import 'package:rig_master/models/rig_preset.dart';
import 'package:rig_master/models/setlist.dart';
import 'package:rig_master/models/tuning_preset.dart';
import 'package:rig_master/screens/gig_mode_screen.dart';
import 'package:rig_master/screens/home_screen.dart';
import 'package:rig_master/services/i18n_service.dart';
import 'package:rig_master/services/review_prompt.dart';
import 'package:rig_master/services/storage_service.dart';
import 'package:rig_master/services/store_partner_service.dart';
import 'package:rig_master/services/tone_engine_service.dart';
import 'package:rig_master/theme.dart';
import 'package:rig_master/widgets/rig_card_share_sheet.dart';
import 'package:rig_master/widgets/rotary_knob.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  group('RigMaster ToneEngine & Models', () {
    final engine = ToneEngineService();
    final starterGear = defaultStarterGear();
    final guitars =
        starterGear.where((g) => g.category == GearCategory.guitar).toList();
    final amps =
        starterGear.where((g) => g.category == GearCategory.amp).toList();
    final pedals =
        starterGear.where((g) => g.category == GearCategory.pedal).toList();

    test('bira Single-Coil Stratocaster za Pink Floyd - Comfortably Numb', () {
      final preset = engine.buildAlgorithmicPreset(
        songQuery: 'Pink Floyd - Comfortably Numb',
        guitars: guitars,
        amps: amps,
        pedals: pedals,
      );

      expect(preset.sections.length, 3);
      expect(preset.sections.first.guitarSetup.gearName, contains('Stratocaster'));
      expect(preset.signalChain, isNotEmpty);
    });

    test('bira Humbucker gitaru (Kramer Assault / Les Paul) za Metallica - Master of Puppets i koristi Coil-Split na Clean uvodu', () {
      final preset = engine.buildAlgorithmicPreset(
        songQuery: 'Metallica - Master of Puppets',
        guitars: guitars,
        amps: amps,
        pedals: pedals,
      );

      expect(preset.sections.length, 3);
      expect(preset.sections[1].guitarSetup.gearName, contains('Kramer Assault'));

      // U Clean Intro sekciji Coil-Split je izvučen (Single-Coil), a u Riff sekciji uvučen (Humbucker)
      final cleanSplit = preset.sections[0].guitarSetup.settings
          .firstWhere((s) => s.controlId == 'coil_split');
      final riffSplit = preset.sections[1].guitarSetup.settings
          .firstWhere((s) => s.controlId == 'coil_split');

      expect(cleanSplit.selectedOption, contains('Single-Coil'));
      expect(riffSplit.selectedOption, contains('Humbucker'));
    });

    test('JSON round-trip za SongRigPreset radi ispravno', () {
      final preset = engine.buildAlgorithmicPreset(
        songQuery: 'Dire Straits - Sultans of Swing',
        guitars: guitars,
        amps: amps,
        pedals: pedals,
      );

      final json = preset.toJson();
      final restored = SongRigPreset.fromJson(json);

      expect(restored.songTitle, preset.songTitle);
      expect(restored.playingEnvironment, preset.playingEnvironment);
      expect(restored.gainStagingStrategy, isNotEmpty);
      expect(restored.sections.length, preset.sections.length);
      expect(
        restored.sections.first.ampSetup.settings.length,
        preset.sections.first.ampSetup.settings.length,
      );
    });

    test('Gain-Staging: koristi Tight Boost (nizak Drive, visok Level) ispred High-Gain pojačala i prilagođava Master/Power za Sobu vs Binu', () {
      final bedroomPreset = engine.buildAlgorithmicPreset(
        songQuery: 'Metallica - Master of Puppets',
        guitars: guitars,
        amps: amps,
        pedals: pedals,
        environment: PlayingEnvironment.bedroom,
      );
      final stagePreset = engine.buildAlgorithmicPreset(
        songQuery: 'Metallica - Master of Puppets',
        guitars: guitars,
        amps: amps,
        pedals: pedals,
        environment: PlayingEnvironment.stageBand,
      );

      final bedroomMaster = bedroomPreset.sections[1].ampSetup.settings
          .firstWhere((s) => s.controlId.contains('master'));
      final stageMaster = stagePreset.sections[1].ampSetup.settings
          .firstWhere((s) => s.controlId.contains('master'));

      expect(stageMaster.numericValue, greaterThan(bedroomMaster.numericValue));

      // Na Boss Katana / High-Gain pojačalu TS9 u solu radi kao Tight Boost (Drive <= 3.0, Level >= 8.0)
      final soloDrivePedal = stagePreset.sections[2].pedalSetups.first;
      final driveKnob = soloDrivePedal.settings
          .firstWhere((s) => s.controlId.contains('drive') || s.controlId.contains('dist'));
      final levelKnob = soloDrivePedal.settings
          .firstWhere((s) => s.controlId.contains('level'));

      expect(driveKnob.numericValue, lessThanOrEqualTo(3.0));
      expect(levelKnob.numericValue, greaterThanOrEqualTo(8.0));
    });

    test('kBuiltInGearCatalog ima preko 70 modela sa validnim kontrolama i jedinstvenim ID-evima', () {
      final catalog = kBuiltInGearCatalog;
      expect(catalog.length, greaterThanOrEqualTo(70));

      final ids = <String>{};
      for (final item in catalog) {
        expect(ids.contains(item.id), isFalse, reason: 'Dupliran ID: ${item.id}');
        ids.add(item.id);

        expect(item.name, isNotEmpty);
        expect(item.brand, isNotEmpty);
        expect(item.controls, isNotEmpty, reason: 'Oprema ${item.name} nema definisane kontrole');

        final ctrlIds = <String>{};
        for (final ctrl in item.controls) {
          expect(ctrlIds.contains(ctrl.id), isFalse,
              reason: 'Duplirana kontrola ${ctrl.id} na ${item.name}');
          ctrlIds.add(ctrl.id);
        }
      }

      final guitarsCount = catalog.where((g) => g.category == GearCategory.guitar).length;
      final ampsCount = catalog.where((g) => g.category == GearCategory.amp).length;
      final pedalsCount = catalog.where((g) => g.category == GearCategory.pedal).length;

      expect(guitarsCount, greaterThanOrEqualTo(15));
      expect(ampsCount, greaterThanOrEqualTo(15));
      expect(pedalsCount, greaterThanOrEqualTo(30));
    });

    test('I18nService podržava svih 5 jezika (sr, en, de, fr, es) i prevodi ključne termine', () {
      final i18n = I18nService.instance;

      i18n.currentLanguage.value = AppLanguage.sr;
      expect(i18n.tabDialer, 'Predlog tona');
      expect(i18n.tabGear, 'Moja oprema');
      expect(i18n.language.flag, '🇷🇸');

      i18n.currentLanguage.value = AppLanguage.en;
      expect(i18n.tabDialer, 'Tone Dialer');
      expect(i18n.tabGear, 'My Gear');
      expect(i18n.language.flag, '🇬🇧');

      i18n.currentLanguage.value = AppLanguage.de;
      expect(i18n.tabDialer, 'Ton-Finder');
      expect(i18n.tabGear, 'Mein Equipment');
      expect(i18n.language.flag, '🇩🇪');

      i18n.currentLanguage.value = AppLanguage.fr;
      expect(i18n.tabDialer, 'Générateur');
      expect(i18n.tabGear, 'Mon matériel');
      expect(i18n.language.flag, '🇫🇷');

      i18n.currentLanguage.value = AppLanguage.es;
      expect(i18n.tabDialer, 'Generador');
      expect(i18n.tabGear, 'Mi equipo');
      expect(i18n.language.flag, '🇪🇸');

      // Vrati na podrazumevani srpski
      i18n.currentLanguage.value = AppLanguage.sr;
    });

    test('Izmena elemenata i kontrola opreme preko copyWith ažurira model i listu kontrola', () {
      final strat = kBuiltInGearCatalog.firstWhere((g) => g.id == 'gtr_fender_strat_sss');
      expect(strat.controls.length, greaterThanOrEqualTo(4));

      // Simulacija korisničke izmene: dodavanje novog Presence potenciometra i promena magneta
      final updatedControls = [
        ...strat.controls,
        const GearControlSpec(
          id: 'custom_presence',
          label: 'Presence / Clarity',
          type: ControlType.knob,
        ),
      ];

      final customModdedStrat = strat.copyWith(
        name: 'Stratocaster Modded Custom',
        controls: updatedControls,
        isCustom: true,
      );

      expect(customModdedStrat.name, 'Stratocaster Modded Custom');
      expect(customModdedStrat.controls.length, strat.controls.length + 1);
      expect(customModdedStrat.controls.last.id, 'custom_presence');
      expect(customModdedStrat.isCustom, isTrue);

      // Provera serijalizacije izmenjene opreme
      final json = customModdedStrat.toJson();
      final revived = GearItem.fromJson(json);
      expect(revived.name, 'Stratocaster Modded Custom');
      expect(revived.controls.length, strat.controls.length + 1);
      expect(revived.controls.last.label, 'Presence / Clarity');
    });

    test('I18nService obezbeđuje sve About i Help prevode na svih 5 jezika', () {
      final i18n = I18nService.instance;
      for (final lang in AppLanguage.values) {
        i18n.setLanguage(lang);
        expect(i18n.aboutApp, isNotEmpty);
        expect(i18n.helpGuide, isNotEmpty);
        expect(i18n.poweredBy, isNotEmpty);
        expect(i18n.website, isNotEmpty);
        expect(i18n.versionLabel, isNotEmpty);
        expect(i18n.helpStep1Title, isNotEmpty);
        expect(i18n.helpStep1Body, isNotEmpty);
        expect(i18n.emptyGarageWelcomeTitle, isNotEmpty);
        expect(i18n.emptyGarageWelcomeSubtitle, isNotEmpty);
        expect(i18n.addGuitarAndAmpFirst, isNotEmpty);
        expect(i18n.privacyGuarantee, isNotEmpty);
      }
      i18n.setLanguage(AppLanguage.sr);
    });

    test('StorageService na svežoj instalaciji počinje sa praznom listom opreme', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      final gear = await storage.loadUserGear();
      expect(gear, isEmpty);
    });

    test('Wizard struktura sadrži sve vrste instrumenata (el, akustična, ozvučena, klasična, bas, ukulele) i pojačala sa validnim modelima', () {
      final catalogIds = kBuiltInGearCatalog.map((e) => e.id).toSet();

      final guitarWizard = wizardStepsForCategory(GearCategory.guitar);
      expect(guitarWizard.map((w) => w.id), containsAll([
        'el_guitar',
        'acoustic_unplugged',
        'acoustic_electro',
        'classical_guitar',
        'bass_guitar',
        'ukulele_inst',
      ]));

      final ampWizard = wizardStepsForCategory(GearCategory.amp);
      expect(ampWizard.map((w) => w.id), containsAll([
        'amp_practice_modeling',
        'amp_combo_stage',
        'amp_head_cabinet',
        'amp_acoustic_cat',
        'amp_bass_cat',
      ]));

      final pedalWizard = wizardStepsForCategory(GearCategory.pedal);
      expect(pedalWizard, isNotEmpty);

      for (final cat in GearCategory.values) {
        for (final step1 in wizardStepsForCategory(cat)) {
          expect(step1.subtypes, isNotEmpty);
          for (final sub in step1.subtypes) {
            expect(sub.itemIds, isNotEmpty);
            for (final id in sub.itemIds) {
              expect(
                catalogIds.contains(id),
                isTrue,
                reason: 'Wizard podtip ${sub.id} referencira nepostojeći ID: $id',
              );
            }
          }
        }
      }
    });

    test('ToneEngine podržava akustične/klasične/ukulele instrumente bez pojačala i bira bas pojačalo za bas gitaru', () {
      final classical = kBuiltInGearCatalog.firstWhere(
        (g) => g.id == 'gtr_yamaha_c40_classical',
      );
      final unpluggedPreset = engine.buildAlgorithmicPreset(
        songQuery: 'Romance Anonimo - Classical Guitar',
        guitars: [classical],
        amps: const [],
        pedals: const [],
      );
      expect(unpluggedPreset.sections.length, 3);
      expect(unpluggedPreset.sections.first.guitarSetup.gearName, contains('C40'));
      expect(unpluggedPreset.sections.first.ampSetup.gearName, contains('Unplugged'));

      final bass = kBuiltInGearCatalog.firstWhere(
        (g) => g.id == 'gtr_fender_precision_bass',
      );
      final bassAmp = kBuiltInGearCatalog.firstWhere(
        (g) => g.id == 'amp_ampeg_svt_rb',
      );
      final guitarAmp = kBuiltInGearCatalog.firstWhere(
        (g) => g.id == 'amp_marshall_jcm800',
      );
      final bassPreset = engine.buildAlgorithmicPreset(
        songQuery: 'Red Hot Chili Peppers - Bass Groove',
        guitars: [bass],
        amps: [guitarAmp, bassAmp],
        pedals: const [],
      );
      expect(bassPreset.sections.first.guitarSetup.gearName, contains('Precision Bass'));
      expect(bassPreset.sections.first.ampSetup.gearName, contains('Ampeg'));
    });

    test('Anti-halucinacija: Musima Euro Classic i klasične/akustične gitare nikada ne dobijaju humbuckere i potenciometre', () async {
      // 1. Direktna pretraga za "Musima Euro Classic" bez vizard konteksta
      final musima = await engine.identifyGearSpecs(
        query: 'Musima Euro Classic',
        category: GearCategory.guitar,
      );
      expect(musima.subType, equals('Klasična gitara (Najlonske žice)'));
      expect(
        musima.controls.any((c) => c.label.toLowerCase().contains('humbucker') || c.id.contains('pickup') || c.id.contains('vol')),
        isFalse,
      );
      expect(musima.controls.map((c) => c.id), containsAll(['picking_pos', 'articulation', 'dynamics']));

      // 2. Bilo koji nepoznat naziv unet unutar Klasične / Akustične kategorije u vizardu
      final customClassical = await engine.identifyGearSpecs(
        query: 'Stara koncertna gitara 1982',
        category: GearCategory.guitar,
        wizardTypeId: 'classical_guitar',
        wizardSubtypeId: 'cls_acoustic',
      );
      expect(customClassical.subType, equals('Klasična gitara (Najlonske žice)'));
      expect(
        customClassical.controls.any((c) => c.id == 'pickup' || c.id == 'coil_split'),
        isFalse,
      );
    });

    test('Štimer i Metronom: SongRigPreset određuje tačan tempo/takt, a štimer bira pravi štim prema pesmi i instrumentu', () {
      // 1. Provera tempa i takta na generisanoj pesmi
      final floyd = engine.buildAlgorithmicPreset(
        songQuery: 'Pink Floyd - Comfortably Numb',
        guitars: guitars,
        amps: amps,
        pedals: pedals,
      );
      expect(floyd.tempoBpm, 63);
      expect(floyd.timeSignature, '4/4');

      final mayer = engine.buildAlgorithmicPreset(
        songQuery: 'John Mayer - Slow Dancing in a Burning Room',
        guitars: guitars,
        amps: amps,
        pedals: pedals,
      );
      expect(mayer.tempoBpm, 67);
      expect(mayer.timeSignature, '6/8');

      // 2. Provera automatskog izbora štima i tipa instrumenta (gitara, bas, ukulele)
      final dropDTuning = resolveTuningPreset(songTuning: 'Drop D (DADGBE)');
      expect(dropDTuning.id, 'gtr_drop_d');
      expect(dropDTuning.strings.first.note, 'D');
      expect(dropDTuning.strings.first.frequency440, closeTo(73.42, 0.05));

      final bass = kBuiltInGearCatalog.firstWhere(
        (g) => g.id == 'gtr_fender_precision_bass',
      );
      final bassTuning = resolveTuningPreset(gear: bass, songTuning: 'E Standard');
      expect(bassTuning.instrumentType, TunerInstrumentType.bass4);
      expect(bassTuning.id, 'bass_4_standard');
      expect(bassTuning.strings.length, 4);

      final uke = kBuiltInGearCatalog.firstWhere(
        (g) => g.id.contains('ukulele'),
      );
      final ukeTuning = resolveTuningPreset(gear: uke);
      expect(ukeTuning.instrumentType, TunerInstrumentType.ukulele);
      expect(ukeTuning.id, 'uke_standard_gcea');

      // 3. Hromatska i string detekcija frekvencije (A4 = 440 Hz -> 0 cents)
      final a4Match = analyzeChromaticPitch(440.0);
      expect(a4Match.noteName, 'A');
      expect(a4Match.octave, 4);
      expect(a4Match.cents.abs(), lessThan(0.1));
      expect(a4Match.isInTune, isTrue);
    });

    test('Lokalizacija liste opreme prevodi termine poput Gitara, Akustična gitara, podtipove i kontrole na Engleski', () {
      final i18n = I18nService.instance;
      
      // Provera subType prevoda
      expect(i18n.localizeSubType('Gitara', AppLanguage.en), 'Guitar');
      expect(i18n.localizeSubType('Akustična gitara (Dreadnought)', AppLanguage.en), 'Acoustic Guitar (Dreadnought)');
      expect(i18n.localizeSubType('Akustična gitara (Concert / OM)', AppLanguage.en), 'Acoustic Guitar (Concert / OM)');
      expect(i18n.localizeSubType('Ozvučena akustična (Cutaway EQ)', AppLanguage.en), 'Electro-Acoustic (Cutaway EQ)');
      expect(i18n.localizeSubType('Klasična gitara (Najlonske žice)', AppLanguage.en), 'Classical Guitar (Nylon Strings)');
      expect(i18n.localizeSubType('Bas gitara (Jazz / Precision)', AppLanguage.en), 'Bass Guitar (Jazz / Precision)');
      expect(i18n.localizeSubType('Pojačalo', AppLanguage.en), 'Amplifier');
      expect(i18n.localizeSubType('Akustično pojačalo (Combo)', AppLanguage.en), 'Acoustic Amplifier (Combo)');
      expect(i18n.localizeSubType('Bas pojačalo (Bass Combo)', AppLanguage.en), 'Bass Amplifier (Bass Combo)');
      expect(i18n.localizeSubType('Sobno pojačalo (Practice Combo)', AppLanguage.en), 'Practice Amp (Combo)');

      // Provera GearItem model metoda
      const acousticItem = GearItem(
        id: 'test_aco',
        brand: 'Yamaha',
        name: 'Akustična Dreadnought',
        category: GearCategory.guitar,
        subType: 'Akustična gitara (Dreadnought)',
        controls: [
          GearControlSpec(id: 'c1', label: 'Pozicija desne ruke'),
          GearControlSpec(id: 'c2', label: 'Magnet (5-Way)'),
        ],
      );
      expect(acousticItem.localizedSubType(AppLanguage.en), 'Acoustic Guitar (Dreadnought)');
      expect(acousticItem.localizedName(AppLanguage.en), 'Acoustic Dreadnought');
      expect(acousticItem.localizedFullName(AppLanguage.en), 'Yamaha Acoustic Dreadnought');
      expect(acousticItem.controls[0].localizedLabel(AppLanguage.en), 'Right Hand Position');
      expect(acousticItem.controls[1].localizedLabel(AppLanguage.en), 'Pickup (5-Way)');

      // Provera GearSetup modela
      const setup = GearSetup(
        gearId: 'test_aco',
        gearName: 'Akustična Dreadnought',
        category: GearCategory.guitar,
        subType: 'Akustična gitara (Dreadnought)',
        settings: [],
      );
      expect(setup.localizedSubType(AppLanguage.en), 'Acoustic Guitar (Dreadnought)');
      expect(setup.localizedGearName(AppLanguage.en), 'Acoustic Dreadnought');

      // Provera Wizard koraka
      final guitarSteps = wizardStepsForCategory(GearCategory.guitar);
      final acousticStep = guitarSteps.firstWhere((s) => s.id == 'acoustic_unplugged');
      expect(acousticStep.localizedTitle(AppLanguage.en), 'Acoustic Guitar (Standard)');
      expect(acousticStep.subtypes.first.localizedTitle(AppLanguage.en), 'Dreadnought / Western');
    });

    test('v2 kompaktni manifest smanjuje veličinu i pravilno hidrira v2 i legacy odgovore', () {
      final starter = defaultStarterGear();
      final g = starter.where((e) => e.category == GearCategory.guitar).toList();
      final a = starter.where((e) => e.category == GearCategory.amp).toList();
      final p = starter.where((e) => e.category == GearCategory.pedal).toList();

      final compact = ToneEngineService.buildCompactGearManifest(
        guitars: g,
        amps: a,
        pedals: p,
      );
      final legacy = {
        'guitars': g.map((e) => e.toJson()).toList(),
        'amps': a.map((e) => e.toJson()).toList(),
        'pedals': p.map((e) => e.toJson()).toList(),
      };
      final compactStr = jsonEncode(compact);
      final legacyStr = jsonEncode(legacy);
      expect(compactStr.length, lessThan((legacyStr.length * 0.55).round()));

      // Simulacija kompaktnog v2 odgovora sa MATE agenta
      final v2Payload = <String, dynamic>{
        'songTitle': 'Comfortably Numb',
        'artist': 'Pink Floyd',
        'genreOrVibe': 'Progressive Rock',
        'tuning': 'E Standard (EADGBE)',
        'tempoBpm': 63,
        'timeSignature': '4/4',
        'whyThisGear': 'Strat single-coil clarity with Katana headroom.',
        'gainStagingStrategy': 'DS-1 into clean amp; DD-8 in FX loop.',
        'playingTips': 'Use bridge pickup with wide vibrato on solo.',
        'sections': [
          {
            'sectionName': 'Clean / Verse',
            'description': 'Glassy clean chords.',
            'guitar': {
              'id': 'gtr_fender_strat_sss',
              'settings': {'pickup': '4: Neck + Middle', 'volume': 8.5, 'tone_neck': 8.0},
            },
            'amp': {
              'id': 'amp_boss_katana',
              'settings': {'amp_type': 'Clean', 'gain': 3.5, 'bass': 6.5, 'master': 3.0},
            },
            'pedals': [
              {
                'id': 'pdl_boss_dd8',
                'placement': 'fxLoop',
                'settings': {'level': 4.5, 'feedback': 4.0, 'time': 5.5},
              },
            ],
          },
          {
            'sectionName': 'Lead / Solo',
            'description': 'Soaring Gilmour lead.',
            'guitar': {
              'settings': {'pickup': '1: Bridge', 'volume': 10.0},
            },
            'amp': {
              'settings': {'amp_type': 'Crunch', 'gain': 5.0, 'master': 3.5},
            },
            'pedals': [
              {
                'id': 'pdl_boss_ds1',
                'placement': 'frontOfAmp',
                'settings': {'dist': 7.5, 'tone': 5.0, 'level': 7.0},
              },
              {
                'id': 'pdl_boss_dd8',
                'placement': 'fxLoop',
                'settings': {'level': 5.5},
              },
            ],
          },
        ],
      };

      final preset = ToneEngineService.parseLlmPresetResponse(
        parsed: v2Payload,
        songQuery: 'Pink Floyd - Comfortably Numb',
        guitars: g,
        amps: a,
        pedals: p,
        environment: PlayingEnvironment.bedroom,
        provider: 'MATE AI',
      );

      expect(preset, isNotNull);
      expect(preset!.sections.length, 2);
      expect(preset.sections.first.guitarSetup.gearName, 'Fender Stratocaster (SSS)');
      expect(preset.sections.first.guitarSetup.settings.length, g.firstWhere((e) => e.id == 'gtr_fender_strat_sss').controls.length);
      expect(
        preset.sections.first.guitarSetup.settings.firstWhere((s) => s.controlId == 'pickup').selectedOption,
        '4: Neck + Middle',
      );
      // Sekcija 2 nasleđuje i ID gitare/pojačala (ako je izostavljen) i neizmenjene kontrole iz sekcije 1
      final soloGuitar = preset.sections[1].guitarSetup;
      expect(soloGuitar.gearId, 'gtr_fender_strat_sss');
      expect(soloGuitar.settings.firstWhere((s) => s.controlId == 'tone_neck').numericValue, 8.0);
      final soloAmp = preset.sections[1].ampSetup;
      expect(soloAmp.settings.firstWhere((s) => s.controlId == 'bass').numericValue, 6.5);
      final soloDd8 = preset.sections[1].pedalSetups.firstWhere((s) => s.gearId == 'pdl_boss_dd8');
      expect(soloDd8.settings.firstWhere((s) => s.controlId == 'feedback').numericValue, 4.0);
      expect(soloDd8.settings.firstWhere((s) => s.controlId == 'time').numericValue, 5.5);
      // DS-1 aktivan u 2. sekciji mora automatski dobiti BYPASS u 1. sekciji
      final verseDs1 = preset.sections.first.pedalSetups.firstWhere((s) => s.gearId == 'pdl_boss_ds1');
      expect(verseDs1.isActive, isFalse);
      expect(verseDs1.placement, SignalPlacement.frontOfAmp);
      // Signal chain se automatski generiše u tačnom redosledu
      expect(preset.signalChain.first, 'Fender Stratocaster (SSS)');
      expect(preset.signalChain.last, 'Boss DD-8 Digital Delay (FX Loop)');
    });
  });

  group('Saved Presets Search', () {
    SongRigPreset makePreset(int index, String title, String artist, String gear) {
      return SongRigPreset(
        id: 'preset_$index',
        songTitle: title,
        artist: artist,
        genreOrVibe: 'Rock',
        tuning: 'E Standard (EADGBE)',
        whyThisGear: '',
        playingTips: '',
        signalChain: const [],
        sections: [
          SongSectionPreset(
            sectionName: 'Main',
            description: '',
            guitarSetup: GearSetup(
              gearId: 'g_$index',
              gearName: gear,
              category: GearCategory.guitar,
              subType: 'Electric',
              settings: const [],
            ),
            ampSetup: const GearSetup(
              gearId: 'a_1',
              gearName: 'Marshall JCM800',
              category: GearCategory.amp,
              subType: 'Tube Amp',
              settings: [],
            ),
          ),
        ],
        createdAt: DateTime(2026, 1, index),
      );
    }

    Future<void> pumpHomeOnSavedTab(
      WidgetTester tester,
      List<SongRigPreset> presets,
    ) async {
      I18nService.instance.currentLanguage.value = AppLanguage.sr;
      SharedPreferences.setMockInitialValues({
        'rig_master_saved_presets_v1':
            jsonEncode(presets.map((p) => p.toJson()).toList()),
      });
      await tester.pumpWidget(
        MaterialApp(
          theme: buildRigTheme(),
          home: const HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LucideIcons.bookmark));
      await tester.pumpAndSettle();
    }

    testWidgets('ne prikazuje search polje kada postoji 4 ili manje sačuvanih preseta',
        (tester) async {
      final presets = [
        makePreset(1, 'Comfortably Numb', 'Pink Floyd', 'Fender Stratocaster'),
        makePreset(2, 'Enter Sandman', 'Metallica', 'ESP Eclipse'),
        makePreset(3, 'Back in Black', 'AC/DC', 'Gibson SG'),
        makePreset(4, 'Little Wing', 'Jimi Hendrix', 'Fender Stratocaster'),
      ];

      await pumpHomeOnSavedTab(tester, presets);

      expect(find.byKey(const Key('saved_presets_search_field')), findsNothing);
      expect(find.text('Comfortably Numb'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Little Wing'), 120);
      expect(find.text('Little Wing'), findsOneWidget);
    });

    testWidgets('prikazuje search polje kada postoji više od 4 preseta i filtrira rezultate',
        (tester) async {
      final presets = [
        makePreset(1, 'Comfortably Numb', 'Pink Floyd', 'Fender Stratocaster'),
        makePreset(2, 'Enter Sandman', 'Metallica', 'ESP Eclipse'),
        makePreset(3, 'Back in Black', 'AC/DC', 'Gibson SG'),
        makePreset(4, 'Little Wing', 'Jimi Hendrix', 'Fender Stratocaster'),
        makePreset(5, 'Sultans of Swing', 'Dire Straits', 'Fender Stratocaster'),
      ];

      await pumpHomeOnSavedTab(tester, presets);

      final searchField = find.byKey(const Key('saved_presets_search_field'));
      expect(searchField, findsOneWidget);

      // Filtriranje po izvođaču
      await tester.enterText(searchField, 'metallica');
      await tester.pumpAndSettle();
      expect(find.text('Enter Sandman'), findsOneWidget);
      expect(find.text('Comfortably Numb'), findsNothing);

      // Filtriranje po opremi
      await tester.enterText(searchField, 'Gibson SG');
      await tester.pumpAndSettle();
      expect(find.text('Back in Black'), findsOneWidget);
      expect(find.text('Enter Sandman'), findsNothing);

      // Nema rezultata
      await tester.enterText(searchField, 'nepostojeca pesma xyz');
      await tester.pumpAndSettle();
      expect(find.text(I18nService.instance.noMatchingSavedPresets), findsOneWidget);

      // Brisanje pretrage preko X dugmeta
      await tester.tap(find.byIcon(LucideIcons.x));
      await tester.pumpAndSettle();
      expect(find.text('Comfortably Numb'), findsOneWidget);

      // Filtriraj na jedan preset i obriši ga -> broj pada na 4, search nestaje i preostala 4 se vide
      await tester.enterText(searchField, 'Sandman');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(ListTile),
          matching: find.text('Enter Sandman'),
        ),
        findsOneWidget,
      );
      // Klik na kantu otvara dijalog za potvrdu; Otkaži zadržava preset
      await tester.tap(find.byIcon(LucideIcons.trash2));
      await tester.pumpAndSettle();
      expect(find.text(I18nService.instance.deletePresetTitle), findsOneWidget);

      await tester.tap(find.text(I18nService.instance.cancelBtn));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(ListTile),
          matching: find.text('Enter Sandman'),
        ),
        findsOneWidget,
      );

      // Potvrda brisanja briše preset -> broj pada na 4, search nestaje i preostala 4 se vide
      await tester.tap(find.byIcon(LucideIcons.trash2));
      await tester.pumpAndSettle();
      await tester.tap(find.text(I18nService.instance.deleteBtn));
      await tester.pumpAndSettle();

      expect(searchField, findsNothing);
      expect(find.text('Comfortably Numb'), findsOneWidget);
      expect(find.text('Enter Sandman'), findsNothing);
    });
  });

  group('ToneEngine LLM Deduplication & Cache', () {
    setUp(() {
      ToneEngineService.clearLlmCache();
      ToneEngineService.debugLlmTransport = null;
    });

    tearDown(() {
      ToneEngineService.clearLlmCache();
      ToneEngineService.debugLlmTransport = null;
    });

    test('deduplikuje paralelne i ponovljene generatePreset pozive za istu pesmu',
        () async {
      var transportCalls = 0;
      ToneEngineService.debugLlmTransport = (prompt) async {
        transportCalls++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return (
          data: <String, dynamic>{
            'songTitle': 'Comfortably Numb',
            'artist': 'Pink Floyd',
            'genreOrVibe': 'Progressive Rock',
            'tuning': 'E Standard (EADGBE)',
            'tempoBpm': 63,
            'timeSignature': '4/4',
            'whyThisGear': 'Strat clarity.',
            'gainStagingStrategy': 'Clean amp + drive.',
            'playingTips': 'Wide vibrato.',
            'sections': [
              {
                'sectionName': 'Solo',
                'description': 'Lead tone',
                'guitar': {
                  'id': 'gtr_fender_strat_sss',
                  'settings': {'volume': 10.0},
                },
                'amp': {
                  'id': 'amp_boss_katana',
                  'settings': {'gain': 5.0},
                },
                'pedals': const [],
              },
            ],
          },
          provider: 'MATE AI',
        );
      };

      final starter = defaultStarterGear();
      final engineA = ToneEngineService();
      final engineB = ToneEngineService();

      // Paralelni pozivi za istu pesmu -> samo 1 transport poziv
      final results = await Future.wait([
        engineA.generatePreset(
          songQuery: 'Pink Floyd - Comfortably Numb',
          availableGear: starter,
        ),
        engineB.generatePreset(
          songQuery: '  pink floyd - comfortably numb  ',
          availableGear: starter,
        ),
      ]);
      expect(transportCalls, 1);
      expect(results[0].songTitle, 'Comfortably Numb');
      expect(results[1].songTitle, 'Comfortably Numb');

      // Ponovljeni poziv iz keša -> i dalje 1 transport poziv
      final cached = await engineA.generatePreset(
        songQuery: 'Pink Floyd - Comfortably Numb',
        availableGear: starter,
      );
      expect(transportCalls, 1);
      expect(cached.songTitle, 'Comfortably Numb');
    });

    test('deduplikuje paralelne i ponovljene identifyGearSpecs pozive', () async {
      var transportCalls = 0;
      ToneEngineService.debugLlmTransport = (prompt) async {
        transportCalls++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return (
          data: <String, dynamic>{
            'brand': 'Ibanez',
            'name': 'Tube Screamer TS808',
            'subType': 'Overdrive Pedal',
            'description': 'Classic mid-hump overdrive.',
            'controls': [
              {'id': 'overdrive', 'label': 'Overdrive', 'type': 'knob'},
              {'id': 'tone', 'label': 'Tone', 'type': 'knob'},
              {'id': 'level', 'label': 'Level', 'type': 'knob'},
            ],
          },
          provider: 'MATE AI',
        );
      };

      final engineA = ToneEngineService();
      final engineB = ToneEngineService();

      final results = await Future.wait([
        engineA.identifyGearSpecs(
          query: 'Ibanez TS808',
          category: GearCategory.pedal,
        ),
        engineB.identifyGearSpecs(
          query: '  ibanez ts808 ',
          category: GearCategory.pedal,
        ),
      ]);
      expect(transportCalls, 1);
      expect(results[0].name, 'Tube Screamer TS808');
      expect(results[1].name, 'Tube Screamer TS808');

      final cached = await engineA.identifyGearSpecs(
        query: 'Ibanez TS808',
        category: GearCategory.pedal,
      );
      expect(transportCalls, 1);
      expect(cached.controls.length, 3);
    });
  });

  group('MATE Client ID & Request Payload', () {
    setUp(() {
      StorageService.clearCachedClientId();
      SharedPreferences.setMockInitialValues({});
    });

    tearDown(() {
      StorageService.clearCachedClientId();
    });

    test('generiše stabilan anonimni clientId sa prefiksom platforme', () async {
      final storage = StorageService();
      final firstId = await storage.getOrCreateClientId();

      expect(
        firstId,
        matches(
          RegExp(
            r'^rm_(ios|android|web|macos|windows|linux|fuchsia)_'
            r'[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );

      // Isti ID iz in-memory keša
      expect(await storage.getOrCreateClientId(), firstId);

      // Isti ID i nakon čišćenja in-memory keša (čita iz SharedPreferences)
      StorageService.clearCachedClientId();
      expect(await storage.getOrCreateClientId(), firstId);
    });

    test('buildMateRequest šalje user, X-MATE-Conversation-Id i čist prompt', () {
      final request = ToneEngineService.buildMateRequest(
        token: 'test-token',
        prompt: 'TASK: PRESET\nsong: "Enter Sandman"',
        conversationId: 'rig_123456',
        clientId: 'rm_ios_550e8400-e29b-41d4-a716-446655440000',
      );

      expect(request.headers['Authorization'], 'Bearer test-token');
      expect(request.headers['Content-Type'], 'application/json');
      expect(request.headers['X-MATE-Conversation-Id'], 'rig_123456');

      expect(request.data['user'], 'rm_ios_550e8400-e29b-41d4-a716-446655440000');
      expect(request.data['stream'], false);
      final messages = request.data['messages'] as List<dynamic>;
      expect(messages.length, 1);
      expect(
        (messages.first as Map<String, dynamic>)['content'],
        'TASK: PRESET\nsong: "Enter Sandman"',
      );

      final withoutUser = ToneEngineService.buildMateRequest(
        token: 'test-token',
        prompt: 'TASK: PRESET',
        conversationId: 'rig_999',
        clientId: null,
      );
      expect(withoutUser.data.containsKey('user'), isFalse);
    });
  });

  group('Catalog v1.1 & Shareable Rig Sheet', () {
    test('prošireni katalog ima preko 110 modela i svi wizard ID-evi su validni', () {
      expect(kBuiltInGearCatalog.length, greaterThanOrEqualTo(110));
      final catalogIds = kBuiltInGearCatalog.map((g) => g.id).toSet();
      expect(catalogIds.length, kBuiltInGearCatalog.length);

      // Ključni uređaji iz MATE statistike i moderni modeleri
      for (final expectedId in const [
        'amp_fender_champion_25',
        'amp_marshall_mg15',
        'amp_roland_cube_20gx',
        'amp_line6_spider_v30',
        'amp_line6_hx_stomp',
        'amp_ik_tonex_one',
        'gtr_harley_benton_te20hh',
        'gtr_sqoe_seib300',
        'gtr_ibanez_gio_grg170dx',
        'pdl_boss_ge7',
        'pdl_mxr_10band_eq',
        'pdl_boss_ds2',
        'pdl_cuvave_cube_baby',
        'pdl_nux_mg300',
      ]) {
        expect(catalogIds.contains(expectedId), isTrue, reason: 'Missing $expectedId');
      }

      // Svaki itemId u wizard-u mora postojati u katalogu
      for (final category in GearCategory.values) {
        for (final type in wizardStepsForCategory(category)) {
          for (final sub in type.subtypes) {
            for (final id in sub.itemIds) {
              expect(
                catalogIds.contains(id),
                isTrue,
                reason: 'Wizard subtype ${sub.id} references unknown itemId $id',
              );
            }
          }
        }
      }
    });

    test('formatShareableText generiše čitljiv rig sheet sa sekcijama, bypass i FX Loop oznakama', () {
      final preset = SongRigPreset(
        id: 'test_share',
        songTitle: 'Comfortably Numb',
        artist: 'Pink Floyd',
        genreOrVibe: 'Progressive Rock',
        tuning: 'E Standard (EADGBE)',
        tempoBpm: 63,
        timeSignature: '4/4',
        whyThisGear: 'Strat + Big Muff + Delay.',
        playingTips: 'Wide vibrato.',
        signalChain: const [
          'Fender Stratocaster (SSS)',
          'Big Muff Pi',
          'Boss Katana (Input)',
          'Boss DD-8 (FX Loop)',
        ],
        sections: [
          SongSectionPreset(
            sectionName: 'Solo',
            description: 'Singing lead tone',
            guitarSetup: const GearSetup(
              gearId: 'gtr_fender_strat_sss',
              gearName: 'Fender Stratocaster (SSS)',
              category: GearCategory.guitar,
              subType: 'Single-Coil (SSS)',
              placement: SignalPlacement.guitar,
              settings: [
                ControlSetting(
                  controlId: 'pickup',
                  label: 'Pickup',
                  type: ControlType.selector,
                  selectedOption: '1: Bridge',
                ),
                ControlSetting(
                  controlId: 'volume',
                  label: 'Volume',
                  type: ControlType.knob,
                  numericValue: 10.0,
                ),
              ],
            ),
            ampSetup: const GearSetup(
              gearId: 'amp_boss_katana',
              gearName: 'Boss Katana 50',
              category: GearCategory.amp,
              subType: 'Modeling Combo',
              placement: SignalPlacement.amp,
              settings: [
                ControlSetting(
                  controlId: 'gain',
                  label: 'Gain',
                  type: ControlType.knob,
                  numericValue: 5.5,
                ),
              ],
            ),
            pedalSetups: const [
              GearSetup(
                gearId: 'pdl_ehx_big_muff',
                gearName: 'Big Muff Pi',
                category: GearCategory.pedal,
                subType: 'Fuzz',
                isActive: true,
                placement: SignalPlacement.frontOfAmp,
                settings: [
                  ControlSetting(
                    controlId: 'sustain',
                    label: 'Sustain',
                    type: ControlType.knob,
                    numericValue: 7.0,
                  ),
                ],
              ),
              GearSetup(
                gearId: 'pdl_boss_dd8',
                gearName: 'Boss DD-8',
                category: GearCategory.pedal,
                subType: 'Delay',
                isActive: true,
                placement: SignalPlacement.fxLoop,
                settings: [
                  ControlSetting(
                    controlId: 'level',
                    label: 'Level',
                    type: ControlType.knob,
                    numericValue: 4.5,
                  ),
                ],
              ),
              GearSetup(
                gearId: 'pdl_ibanez_ts9',
                gearName: 'Ibanez TS9',
                category: GearCategory.pedal,
                subType: 'Overdrive',
                isActive: false,
                placement: SignalPlacement.frontOfAmp,
                settings: [],
              ),
            ],
          ),
        ],
        createdAt: DateTime(2026, 12, 3),
        playingEnvironment: PlayingEnvironment.bedroom,
      );

      final text = preset.formatShareableText(AppLanguage.en);
      expect(text, contains('Pink Floyd — Comfortably Numb'));
      expect(text, contains('E Standard (EADGBE)'));
      expect(text, contains('63 BPM (4/4)'));
      expect(text, contains('Fender Stratocaster (SSS) → Big Muff Pi'));
      expect(text, contains('▸ Solo'));
      expect(text, contains('Gain: 5.5'));
      expect(text, contains('[FX Loop] Boss DD-8'));
      expect(text, contains('Ibanez TS9 [BYPASS]'));
      expect(text, contains('Dialed with RigMaster'));
    });
  });

  group('In-App Review Prompt', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('shouldAskForReview poštuje minimalan broj preseta, dana i alreadyAsked', () {
      final firstSeen = DateTime(2026, 12, 1, 10, 0);

      // Premalo preseta
      expect(
        shouldAskForReview(
          presetCount: minPresetsForReview - 1,
          firstSeen: firstSeen,
          alreadyAsked: false,
          now: firstSeen.add(const Duration(days: minDaysForReview + 1)),
        ),
        isFalse,
      );

      // Premalo dana
      expect(
        shouldAskForReview(
          presetCount: minPresetsForReview,
          firstSeen: firstSeen,
          alreadyAsked: false,
          now: firstSeen.add(const Duration(days: minDaysForReview - 1)),
        ),
        isFalse,
      );

      // Već pitano
      expect(
        shouldAskForReview(
          presetCount: minPresetsForReview + 5,
          firstSeen: firstSeen,
          alreadyAsked: true,
          now: firstSeen.add(const Duration(days: 10)),
        ),
        isFalse,
      );

      // firstSeen je null
      expect(
        shouldAskForReview(
          presetCount: minPresetsForReview + 5,
          firstSeen: null,
          alreadyAsked: false,
          now: firstSeen.add(const Duration(days: 10)),
        ),
        isFalse,
      );

      // Svi uslovi ispunjeni -> true
      expect(
        shouldAskForReview(
          presetCount: minPresetsForReview,
          firstSeen: firstSeen,
          alreadyAsked: false,
          now: firstSeen.add(const Duration(days: minDaysForReview)),
        ),
        isTrue,
      );
    });

    test('recordPresetGenerated beleži firstSeen i uvećava brojač preseta', () async {
      final t0 = DateTime(2026, 12, 1, 12, 0);
      final t1 = DateTime(2026, 12, 4, 12, 0);

      await recordPresetGenerated(now: t0);
      await recordPresetGenerated(now: t1);
      await recordPresetGenerated(now: t1);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('rig_master_review_first_seen'), t0.toIso8601String());
      expect(prefs.getInt('rig_master_review_preset_count'), 3);
    });
  });

  group('Tweak & Save, Personal Notes & JSON Backup/Restore', () {
    test('userNotes i izmenjene kontrole preživljavaju JSON round-trip i ulaze u share tekst', () {
      final starter = defaultStarterGear();
      final engine = ToneEngineService();
      final preset = engine.buildAlgorithmicPreset(
        songQuery: 'Pink Floyd - Comfortably Numb',
        guitars: starter.where((g) => g.category == GearCategory.guitar).toList(),
        amps: starter.where((g) => g.category == GearCategory.amp).toList(),
        pedals: starter.where((g) => g.category == GearCategory.pedal).toList(),
      );

      final firstSec = preset.sections.first;
      final tweakedAmpSettings = firstSec.ampSetup.settings
          .map((s) => s.controlId == 'gain' ? s.copyWith(numericValue: 7.5) : s)
          .toList();
      final updatedSections = [
        firstSec.copyWith(
          ampSetup: firstSec.ampSetup.copyWith(settings: tweakedAmpSettings),
        ),
        ...preset.sections.skip(1),
      ];
      final tweaked = preset.copyWith(
        sections: updatedSections,
        userNotes: 'Kapodaster na 2. pragu, svirati na neck pickupu.',
      );

      final roundTripped = SongRigPreset.fromJson(tweaked.toJson());
      expect(
        roundTripped.userNotes,
        'Kapodaster na 2. pragu, svirati na neck pickupu.',
      );
      final gainSetting = roundTripped.sections.first.ampSetup.settings
          .firstWhere((s) => s.controlId == 'gain');
      expect(gainSetting.numericValue, 7.5);
      expect(
        roundTripped.formatShareableText(AppLanguage.sr),
        contains('Kapodaster na 2. pragu'),
      );
    });

    test('exportBackupJson, parseBackupJson i mergeBackup rade round-trip i deduplikuju po ID-u', () {
      final starter = defaultStarterGear();
      final engine = ToneEngineService();
      final p1 = engine.buildAlgorithmicPreset(
        songQuery: 'Metallica - Enter Sandman',
        guitars: starter.where((g) => g.category == GearCategory.guitar).toList(),
        amps: starter.where((g) => g.category == GearCategory.amp).toList(),
        pedals: starter.where((g) => g.category == GearCategory.pedal).toList(),
      ).copyWith(userNotes: 'Drop D test');

      final jsonStr = StorageService.exportBackupJson(
        gear: starter.take(3).toList(),
        presets: [p1],
      );

      final parsed = StorageService.parseBackupJson(jsonStr);
      expect(parsed.gear.length, 3);
      expect(parsed.presets.length, 1);
      expect(parsed.presets.first.userNotes, 'Drop D test');

      // Merge ne duplira postojeće ID-eve
      final merged = StorageService.mergeBackup(
        existingGear: starter.take(2).toList(),
        existingPresets: [p1],
        importedGear: parsed.gear,
        importedPresets: parsed.presets,
      );
      expect(merged.gear.length, 3);
      expect(merged.presets.length, 1);

      // Neispravan JSON baca FormatException
      expect(
        () => StorageService.parseBackupJson('not json'),
        throwsFormatException,
      );
      expect(
        () => StorageService.parseBackupJson('{"foo": 123}'),
        throwsFormatException,
      );
    });
  });

  group('v1.3.0: Modelers, Setlists, Gig Mode & Rig Card Share', () {
    test('prošireni katalog sadrži popularne digitalne modelere i multi-FX procesore sa validnim wizard referencama', () {
      final ids = kBuiltInGearCatalog.map((g) => g.id).toSet();
      expect(ids.length, kBuiltInGearCatalog.length);

      const expectedNewIds = [
        'amp_positive_grid_spark_2',
        'amp_line6_catalyst_cx',
        'amp_fender_tone_master_pro',
        'amp_kemper_profiler_player',
        'amp_fractal_fm3',
        'amp_boss_ir2',
        'amp_uafx_dream_65',
        'amp_nux_mighty_air',
        'pdl_boss_gx100',
        'pdl_headrush_mx5',
        'pdl_mooer_ge200',
        'pdl_hotone_ampero_ii',
        'pdl_nux_mg30',
        'pdl_line6_hx_effects',
      ];
      for (final id in expectedNewIds) {
        expect(ids.contains(id), isTrue, reason: 'Missing catalog item: $id');
      }

      // Svaki ID referenciran u wizardu mora postojati u katalogu
      for (final cat in GearCategory.values) {
        for (final type in wizardStepsForCategory(cat)) {
          for (final sub in type.subtypes) {
            for (final itemId in sub.itemIds) {
              expect(
                ids.contains(itemId),
                isTrue,
                reason: 'Wizard references unknown itemId: $itemId',
              );
            }
          }
        }
      }
    });

    test('RigSetlist JSON round-trip i StorageService čuvanje/backup setlista', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      final now = DateTime.utc(2026, 12, 6, 20, 0);
      final setlist = RigSetlist(
        id: 'setlist_1',
        name: 'Proba petak',
        notes: 'Studio B, poneti rezervne žice',
        presetIds: const ['preset_a', 'preset_b'],
        createdAt: now,
        updatedAt: now,
      );

      await storage.saveSetlists([setlist]);
      final loaded = await storage.loadSetlists();
      expect(loaded.length, 1);
      expect(loaded.first.name, 'Proba petak');
      expect(loaded.first.presetIds, ['preset_a', 'preset_b']);

      final backupJson = StorageService.exportBackupJson(
        gear: const [],
        presets: const [],
        setlists: [setlist],
      );
      final parsed = StorageService.parseBackupJson(backupJson);
      expect(parsed.setlists.length, 1);
      expect(parsed.setlists.first.notes, 'Studio B, poneti rezervne žice');
    });

    testWidgets('GigModeScreen prikazuje pesme, NEXT UP najavu i prelazi na sledeću pesmu', (tester) async {
      await I18nService.instance.setLanguage(AppLanguage.sr);
      final starter = defaultStarterGear();
      final engine = ToneEngineService();
      final guitars = starter.where((g) => g.category == GearCategory.guitar).toList();
      final amps = starter.where((g) => g.category == GearCategory.amp).toList();
      final pedals = starter.where((g) => g.category == GearCategory.pedal).toList();

      final p1 = engine.buildAlgorithmicPreset(
        songQuery: 'Pink Floyd - Comfortably Numb',
        guitars: guitars,
        amps: amps,
        pedals: pedals,
      ).copyWith(userNotes: 'Počni na neck pickupu');
      final p2 = engine.buildAlgorithmicPreset(
        songQuery: 'Metallica - Enter Sandman',
        guitars: guitars,
        amps: amps,
        pedals: pedals,
      );

      final setlist = RigSetlist(
        id: 'gig_1',
        name: 'Klub Svirka',
        presetIds: [p1.id, p2.id],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildRigTheme(),
          home: GigModeScreen(
            setlist: setlist,
            presets: [p1, p2],
            userGear: starter,
            allSavedPresets: [p1, p2],
            onToggleSavePreset: (_) {},
            onUpdatePreset: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Klub Svirka'), findsOneWidget);
      expect(find.text('Počni na neck pickupu'), findsOneWidget);
      expect(find.textContaining('Enter Sandman'), findsOneWidget);
      expect(find.byType(RotaryKnob), findsWidgets);

      // Prelazak na sledeću pesmu preko dugmeta Sledeća
      await tester.tap(find.text('Sledeća'));
      await tester.pumpAndSettle();

      expect(find.text('Gig Mode • 2 / 2'), findsOneWidget);
      expect(find.text('Kraj setliste'), findsOneWidget);
    });

    testWidgets('RigCardShareSheet prikazuje vizuelnu Rig Karticu sa signalnim lancem i RIGMASTER potpisom', (tester) async {
      await I18nService.instance.setLanguage(AppLanguage.en);
      final starter = defaultStarterGear();
      final engine = ToneEngineService();
      final preset = engine.buildAlgorithmicPreset(
        songQuery: 'Dire Straits - Sultans of Swing',
        guitars: starter.where((g) => g.category == GearCategory.guitar).toList(),
        amps: starter.where((g) => g.category == GearCategory.amp).toList(),
        pedals: starter.where((g) => g.category == GearCategory.pedal).toList(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildRigTheme(),
          home: Scaffold(
            body: RigCardShareSheet(
              preset: preset,
              sectionIndex: 0,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rig Card Preview'), findsOneWidget);
      expect(find.text('RIGMASTER'), findsOneWidget);
      expect(find.text('Dialed with RigMaster'), findsOneWidget);
      expect(find.text('Share PNG Image'), findsOneWidget);
      expect(find.byType(RotaryKnob), findsWidgets);
    });
  });

  group('Regional Store Partners & Affiliate / B2B Links', () {
    setUp(() {
      StorePartnerService.instance.resetForTesting();
    });

    test('podrazumevano su sve prodavnice isključene i uključuju se jedna po jedna po zoni', () async {
      SharedPreferences.setMockInitialValues({});
      final svc = StorePartnerService.instance;
      final ts9 = kBuiltInGearCatalog.firstWhere((g) => g.id == 'pdl_ibanez_ts9');

      // Podrazumevano (dok se ne uključi nijedna u partners.json): linkovi se ne prikazuju nigde
      expect(svc.hasAnyEnabledPartner, isFalse);
      expect(svc.activePartner(deviceCountryCode: 'DE'), isNull);
      expect(svc.activePartner(deviceCountryCode: 'US'), isNull);
      expect(svc.activePartner(deviceCountryCode: 'RS'), isNull);
      expect(
        svc.resolveOfferForGear(ts9, placement: 'preset_upgrade', deviceCountryCode: 'DE'),
        isNull,
      );

      // Uključimo SAMO EU (Thomann): korisnici u DE/FR vide Thomann, ali US/BR/RS NE vide linkove!
      svc.applyPartnerConfigJson('''
      {
        "schemaVersion": 1,
        "markets": {
          "EU": {
            "storeName": "Thomann",
            "searchUrlTemplate": "https://www.thomann.de/intl/search_dir.html?sw={query}&affid=1234",
            "enabled": true
          }
        }
      }
      ''');

      expect(svc.hasAnyEnabledPartner, isTrue);
      expect(svc.enabledMarketCodes, ['EU']);
      expect(svc.activePartner(deviceCountryCode: 'DE')?.storeName, 'Thomann');
      expect(svc.activePartner(deviceCountryCode: 'FR')?.storeName, 'Thomann');
      expect(svc.activePartner(deviceCountryCode: 'US'), isNull);
      expect(svc.activePartner(deviceCountryCode: 'BR'), isNull);
      expect(svc.activePartner(deviceCountryCode: 'RS'), isNull);
      expect(
        svc.resolveOfferForGear(ts9, placement: 'preset_upgrade', deviceCountryCode: 'US'),
        isNull,
      );

      // Ručni override na EU prikazuje Thomann i korisniku u RS (za testiranje)
      await svc.setMarketOverride('EU');
      expect(svc.activePartner(deviceCountryCode: 'RS')?.storeName, 'Thomann');

      await svc.setMarketOverride('AUTO');
      expect(svc.activePartner(deviceCountryCode: 'RS'), isNull);
    });

    test('parsira daljinski partners.json sa RS kuponom i direktnim cenama i dodaje UTM parametre', () {
      final svc = StorePartnerService.instance;
      const sampleJson = '''
      {
        "schemaVersion": 1,
        "markets": {
          "RS": {
            "storeName": "Mitros Demo RS",
            "couponCode": "RIGMASTER5",
            "couponLabel": "5% popusta",
            "searchUrlTemplate": "https://mitros.example.rs/pretraga?q={query}",
            "itemOverrides": {
              "pdl_ibanez_ts9": {
                "url": "https://mitros.example.rs/proizvod/ts9",
                "priceText": "14.990 RSD",
                "inStock": true
              }
            }
          }
        }
      }
      ''';

      expect(svc.applyPartnerConfigJson(sampleJson), isTrue);

      final ts9 = kBuiltInGearCatalog.firstWhere((g) => g.id == 'pdl_ibanez_ts9');
      final directOffer = svc.resolveOfferForGear(
        ts9,
        placement: 'preset_upgrade',
        deviceCountryCode: 'RS',
      );
      expect(directOffer, isNotNull);
      expect(directOffer!.isDirectProduct, isTrue);
      expect(directOffer.priceText, '14.990 RSD');
      expect(directOffer.partner.couponCode, 'RIGMASTER5');
      expect(directOffer.url, contains('utm_source=rigmaster'));
      expect(directOffer.url, contains('utm_campaign=preset_upgrade'));

      final katana = kBuiltInGearCatalog.firstWhere((g) => g.id == 'amp_boss_katana');
      final searchOffer = svc.resolveOfferForGear(
        katana,
        placement: 'catalog_browse',
        deviceCountryCode: 'RS',
      );
      expect(searchOffer, isNotNull);
      expect(searchOffer!.isDirectProduct, isFalse);
      expect(searchOffer.url, contains('mitros.example.rs/pretraga'));
      expect(searchOffer.url, contains('utm_campaign=catalog_browse'));
    });

    test('recommendUpgradeGear predlaže pedale, gitare i pojačala koja korisnik nema u garaži', () {
      final svc = StorePartnerService.instance;
      final engine = ToneEngineService();

      // Korisnik ima samo Single-Coil Strat + Katana (nema Humbucker ni pedale) -> za Metallicu predlaže DS-1 i Les Paul
      final stratOnlyGear = [
        kBuiltInGearCatalog.firstWhere((g) => g.id == 'gtr_fender_strat_sss'),
        kBuiltInGearCatalog.firstWhere((g) => g.id == 'amp_boss_katana'),
      ];
      final metalPreset = engine.buildAlgorithmicPreset(
        songQuery: 'Metallica - Master of Puppets',
        guitars: [stratOnlyGear[0]],
        amps: [stratOnlyGear[1]],
        pedals: const [],
      );
      final metalRecs = svc.recommendUpgradeGear(
        preset: metalPreset,
        userGear: stratOnlyGear,
      );
      expect(metalRecs.length, 2);
      expect(metalRecs.map((g) => g.id), containsAll(['pdl_boss_ds1', 'gtr_gibson_les_paul']));

      // Korisnik sa bazičnim sobnim pojačalom (Frontman 20G) + pedale -> predlaže Boss Katana upgrade
      final basicAmpGear = [
        kBuiltInGearCatalog.firstWhere((g) => g.id == 'gtr_fender_strat_sss'),
        kBuiltInGearCatalog.firstWhere((g) => g.id == 'amp_fender_frontman_20g'),
        kBuiltInGearCatalog.firstWhere((g) => g.id == 'pdl_ibanez_ts9'),
        kBuiltInGearCatalog.firstWhere((g) => g.id == 'pdl_boss_dd8'),
        kBuiltInGearCatalog.firstWhere((g) => g.id == 'pdl_boss_rv6'),
      ];
      final floydPreset = engine.buildAlgorithmicPreset(
        songQuery: 'Pink Floyd - Comfortably Numb',
        guitars: [basicAmpGear[0]],
        amps: [basicAmpGear[1]],
        pedals: basicAmpGear.sublist(2),
      );
      final ampRecs = svc.recommendUpgradeGear(
        preset: floydPreset,
        userGear: basicAmpGear,
      );
      expect(ampRecs, isNotEmpty);
      expect(ampRecs.first.id, 'amp_boss_katana');
    });

    test('podržava deep-link affiliate wrapper URL ({encodedQuery} i appendUtm: false) bez uticaja na standardne partnere', () {
      final svc = StorePartnerService.instance;
      svc.resetForTesting();

      const wrapperJson = '''
{
  "schemaVersion": 1,
  "markets": {
    "GLOBAL": {
      "storeName": "Reverb",
      "searchUrlTemplate": "https://www.awin1.com/cread.php?awinmid=67144&awinaffid=99999&ued=https%3A%2F%2Freverb.com%2Fmarketplace%3Fquery%3D{encodedQuery}",
      "enabled": true,
      "appendUtm": false
    },
    "EU": {
      "storeName": "Thomann",
      "searchUrlTemplate": "https://www.thomann.de/intl/search_dir.html?sw={query}&affid=1234",
      "enabled": true
    }
  }
}
''';
      expect(svc.applyPartnerConfigJson(wrapperJson), isTrue);

      const gearWithSpecial = GearItem(
        id: 'pdl_test_amp_fx',
        brand: 'Keeley',
        name: 'D&M Drive',
        category: GearCategory.pedal,
        subType: 'Overdrive',
        controls: [],
      );

      final reverbOffer = svc.resolveOfferForGear(
        gearWithSpecial,
        placement: 'catalog_browse',
        deviceCountryCode: 'BR',
      );
      expect(reverbOffer, isNotNull);
      expect(reverbOffer!.url, startsWith('https://www.awin1.com/cread.php?'));
      // Dvostruko enkodovan upit ostaje unutar ued parametra i nema dodatih utm_* na Awin domenu
      expect(reverbOffer.url, contains('Keeley%2BD%2526M%2BDrive'));
      expect(reverbOffer.url, isNot(contains('utm_source')));
      final parsedWrapper = Uri.parse(reverbOffer.url);
      expect(
        parsedWrapper.queryParameters['ued'],
        'https://reverb.com/marketplace?query=Keeley+D%26M+Drive',
      );

      // Standardni partner (Thomann) bez appendUtm i dalje normalno dobija UTM i čuva affid
      final thomannOffer = svc.resolveOfferForGear(
        gearWithSpecial,
        placement: 'preset_upgrade',
        deviceCountryCode: 'DE',
      );
      expect(thomannOffer, isNotNull);
      expect(thomannOffer!.url, contains('affid=1234'));
      expect(thomannOffer.url, contains('utm_source=rigmaster'));
      expect(thomannOffer.url, contains('utm_campaign=preset_upgrade'));
    });
  });

  group('Gear Availability & Per-Query Selection', () {
    tearDown(() {
      ToneEngineService.debugLlmTransport = null;
      ToneEngineService.clearLlmCache();
      I18nService.instance.currentLanguage.value = AppLanguage.sr;
    });

    test('GearItem čuva isEnabled i unavailableNote kroz JSON i backup uz kompatibilnost sa starim JSON-om', () {
      final strat = kBuiltInGearCatalog
          .firstWhere((g) => g.id == 'gtr_fender_strat_sss');

      // Legacy JSON bez novih polja podrazumeva isEnabled: true i praznu napomenu
      final legacyJson = Map<String, dynamic>.from(strat.toJson())
        ..remove('isEnabled')
        ..remove('unavailableNote');
      final fromLegacy = GearItem.fromJson(legacyJson);
      expect(fromLegacy.isEnabled, isTrue);
      expect(fromLegacy.unavailableNote, isEmpty);

      // Novi format čuva isEnabled: false i korisničku napomenu kroz backup round-trip
      final disabledStrat = strat.copyWith(
        isEnabled: false,
        unavailableNote: 'Na popravci',
      );
      final backup = StorageService.exportBackupJson(
        gear: [disabledStrat],
        presets: const [],
      );
      final parsed = StorageService.parseBackupJson(backup);
      expect(parsed.gear.length, 1);
      expect(parsed.gear.first.isEnabled, isFalse);
      expect(parsed.gear.first.unavailableNote, 'Na popravci');
    });

    test('ToneEngineService.generatePreset isključuje disablovanu opremu iz upita', () async {
      ToneEngineService.clearLlmCache();
      final engine = ToneEngineService();
      final starter = defaultStarterGear();
      final stratDisabled = starter.map((g) {
        if (g.id == 'gtr_fender_strat_sss') {
          return g.copyWith(isEnabled: false, unavailableNote: 'Pozajmio Marku');
        }
        return g;
      }).toList();

      String? capturedPrompt;
      ToneEngineService.debugLlmTransport = (prompt) async {
        capturedPrompt = prompt;
        return null; // fallback na lokalni algoritam posle provere prompta
      };

      final preset = await engine.generatePreset(
        songQuery: 'Pink Floyd - Comfortably Numb',
        availableGear: stratDisabled,
      );

      expect(capturedPrompt, isNotNull);
      expect(capturedPrompt, isNot(contains('gtr_fender_strat_sss')));
      expect(preset.sections.first.guitarSetup.gearId, isNot('gtr_fender_strat_sss'));
    });

    testWidgets('My Gear omogućava privremeno isključivanje sa napomenom i vraćanje jednim klikom', (tester) async {
      I18nService.instance.currentLanguage.value = AppLanguage.sr;
      final starter = defaultStarterGear();
      SharedPreferences.setMockInitialValues({
        'rig_master_user_gear_v2':
            jsonEncode(starter.map((g) => g.toJson()).toList()),
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: buildRigTheme(),
          home: const HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Prelaz na Moja oprema tab
      await tester.tap(find.text('Moja oprema'));
      await tester.pumpAndSettle();

      // Klik na dugme za privremeno isključivanje Stratocastera
      final toggleKey = find.byKey(const Key('gear_toggle_gtr_fender_strat_sss'));
      expect(toggleKey, findsOneWidget);
      await tester.tap(toggleKey);
      await tester.pumpAndSettle();

      // Unos slobodne napomene u dijalogu i potvrda
      await tester.enterText(
        find.byKey(const Key('disable_gear_note_field')),
        'Na popravci kod majstora',
      );
      await tester.tap(find.byKey(const Key('disable_gear_confirm_btn')));
      await tester.pumpAndSettle();

      final totalGuitars =
          starter.where((g) => g.category == GearCategory.guitar).length;
      // Kartica prikazuje status i napomenu, a sekcija pokazuje (N-1)/N
      expect(find.textContaining('Na popravci kod majstora'), findsOneWidget);
      expect(
        find.textContaining('(${totalGuitars - 1}/$totalGuitars)'),
        findsOneWidget,
      );

      // Na Home tabu se vidi indikator "1 isključeno"
      await tester.tap(find.text('Predlog tona'));
      await tester.pumpAndSettle();
      expect(find.text('1 isključeno'), findsOneWidget);

      // Povratak na Moja oprema i vraćanje jednim klikom
      await tester.tap(find.text('Moja oprema'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('gear_enable_btn_gtr_fender_strat_sss')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Na popravci kod majstora'), findsNothing);
    });

    testWidgets('Dial Tone picker bira podskup aktivne opreme, ne dozvoljava jednokratno uključivanje disablovane i šalje samo izabranu opremu', (tester) async {
      I18nService.instance.currentLanguage.value = AppLanguage.sr;
      ToneEngineService.clearLlmCache();

      final starter = defaultStarterGear().map((g) {
        if (g.id == 'pdl_boss_ds1') {
          return g.copyWith(isEnabled: false, unavailableNote: 'Pozajmio Marku');
        }
        return g;
      }).toList();

      SharedPreferences.setMockInitialValues({
        'rig_master_user_gear_v2':
            jsonEncode(starter.map((g) => g.toJson()).toList()),
      });

      String? capturedPrompt;
      ToneEngineService.debugLlmTransport = (prompt) async {
        capturedPrompt = prompt;
        return null;
      };

      await tester.pumpWidget(
        MaterialApp(
          theme: buildRigTheme(),
          home: const HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Podrazumevano prikazuje neupadljivi red sa svom aktivnom opremom
      final selectorBar = find.byKey(const Key('query_gear_selector_bar'));
      expect(selectorBar, findsOneWidget);
      expect(find.textContaining('Sva aktivna oprema'), findsOneWidget);

      // Otvaranje picker-a za ovaj upit
      await tester.tap(selectorBar);
      await tester.pumpAndSettle();

      // Disablovana pedala NEMA checkbox (ne može jednokratno da se uključi)
      expect(find.byKey(const Key('query_gear_option_pdl_boss_ds1')), findsNothing);

      // Isključujemo Stratocaster samo za ovaj upit (na vrhu liste je)
      await tester.tap(find.byKey(const Key('query_gear_option_gtr_fender_strat_sss')));
      await tester.pumpAndSettle();

      // Skrolujemo naniže da proverimo read-only sekciju za disablovanu opremu
      await tester.scrollUntilVisible(
        find.byKey(const Key('query_gear_disabled_section')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.byKey(const Key('query_gear_disabled_section')), findsOneWidget);
      expect(find.text('Pozajmio Marku'), findsOneWidget);

      // Primena izbora
      await tester.tap(find.byKey(const Key('query_gear_apply_btn')));
      await tester.pumpAndSettle();

      // Red sada pokazuje sužen izbor i Reset dugme
      expect(find.textContaining('Za ovaj upit:'), findsOneWidget);
      expect(find.byKey(const Key('query_gear_reset_btn')), findsOneWidget);

      // Slanje upita za pesmu -> šalje se samo izabrana aktivna oprema (bez Stratocastera i bez disablovanog DS-1)
      await tester.enterText(
        find.byType(TextField).first,
        'Pink Floyd - Comfortably Numb',
      );
      await tester.pump();
      await tester.tap(find.byType(FilledButton).first);
      await tester.pumpAndSettle();

      expect(capturedPrompt, isNotNull);
      expect(capturedPrompt, isNot(contains('gtr_fender_strat_sss')));
      expect(capturedPrompt, isNot(contains('pdl_boss_ds1')));
      expect(capturedPrompt, contains('gtr_kramer_assault_fr'));
    });

    test('I18nService obezbeđuje sve nove prevode za dostupnost opreme na svih 5 jezika', () {
      final i18n = I18nService.instance;
      for (final lang in AppLanguage.values) {
        i18n.currentLanguage.value = lang;
        expect(i18n.gearDisabledBadge, isNotEmpty);
        expect(i18n.disableGearDialogTitle, isNotEmpty);
        expect(i18n.disableGearDialogMessage('Test'), contains('Test'));
        expect(i18n.gearUnavailableNoteLabel, isNotEmpty);
        expect(i18n.gearUnavailableNoteHint, isNotEmpty);
        expect(i18n.queryGearAllActiveLabel(5), contains('5'));
        expect(i18n.queryGearCustomLabel(2, 5), contains('2'));
        expect(i18n.applySelectionBtn(2, 5), contains('2'));
        expect(i18n.disabledInMyGearTitle(1), contains('1'));
        expect(i18n.disabledInMyGearHint, isNotEmpty);
      }
    });

    test('I18nService.detectFromLocales pravilno prepoznaje sistemski jezik uz EN fallback', () {
      expect(I18nService.detectFromLocales([const Locale('en', 'US')]), AppLanguage.en);
      expect(I18nService.detectFromLocales([const Locale('en', 'US'), const Locale('sr', 'RS')]), AppLanguage.en);
      expect(I18nService.detectFromLocales([const Locale('sr', 'RS')]), AppLanguage.sr);
      expect(I18nService.detectFromLocales([const Locale('hr', 'HR')]), AppLanguage.sr);
      expect(I18nService.detectFromLocales([const Locale('bs', 'BA')]), AppLanguage.sr);
      expect(I18nService.detectFromLocales([const Locale('de', 'DE')]), AppLanguage.de);
      expect(I18nService.detectFromLocales([const Locale('fr', 'FR')]), AppLanguage.fr);
      expect(I18nService.detectFromLocales([const Locale('es', 'ES')]), AppLanguage.es);
      expect(I18nService.detectFromLocales([const Locale('ja', 'JP')]), AppLanguage.en);
      expect(I18nService.detectFromLocales([const Locale('it', 'IT'), const Locale('de', 'DE')]), AppLanguage.de);
      expect(I18nService.detectFromLocales(const []), AppLanguage.en);
    });

    test('I18nService.init koristi sistemski jezik na svežoj instalaciji i poštuje sačuvani izbor', () async {
      final i18n = I18nService.instance;

      // Sveža instalacija: nema sačuvanog jezika -> detektuje sistemski
      SharedPreferences.setMockInitialValues({});
      await i18n.init(deviceLocales: [const Locale('en', 'US')]);
      expect(i18n.language, AppLanguage.en);

      await i18n.init(deviceLocales: [const Locale('de', 'AT')]);
      expect(i18n.language, AppLanguage.de);

      await i18n.init(deviceLocales: [const Locale('sr', 'RS')]);
      expect(i18n.language, AppLanguage.sr);

      await i18n.init(deviceLocales: [const Locale('pt', 'BR')]);
      expect(i18n.language, AppLanguage.en);

      // Korisnik je eksplicitno izabrao jezik -> ima prednost nad sistemskim
      await i18n.setLanguage(AppLanguage.fr);
      await i18n.init(deviceLocales: [const Locale('en', 'US')]);
      expect(i18n.language, AppLanguage.fr);
    });

    test('I18nService lokalizuje sve poruke grešaka i notifikacija na svih 5 jezika', () async {
      final i18n = I18nService.instance;
      for (final lang in AppLanguage.values) {
        i18n.currentLanguage.value = lang;
        expect(i18n.enterSongOrArtistError, isNotEmpty);
        expect(i18n.enterBrandAndModelError, isNotEmpty);
        expect(i18n.enterBrandOrModelForAiHint, isNotEmpty);
        expect(i18n.gearAddedNotification('Fender Strat'), contains('Fender Strat'));
        expect(i18n.addGuitarAndAmpFirstFor(lang), isNotEmpty);
      }

      // ToneEngineService baca lokalizovanu grešku kad nedostaje oprema ili upit
      i18n.currentLanguage.value = AppLanguage.en;
      final testEngine = ToneEngineService();
      await expectLater(
        testEngine.generatePreset(
          songQuery: 'AC/DC - Back in Black',
          availableGear: const [],
          language: AppLanguage.en,
        ),
        throwsA(
          predicate((e) => e.toString().contains('Add at least one guitar')),
        ),
      );
      await expectLater(
        testEngine.identifyGearSpecs(query: '   ', category: GearCategory.guitar),
        throwsA(
          predicate((e) => e.toString().contains('Enter a brand and model name')),
        ),
      );
    });
  });
}
