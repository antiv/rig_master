import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rig_master/constants/gear_catalog.dart';
import 'package:rig_master/models/gear_item.dart';
import 'package:rig_master/models/rig_preset.dart';
import 'package:rig_master/models/tuning_preset.dart';
import 'package:rig_master/services/i18n_service.dart';
import 'package:rig_master/services/storage_service.dart';
import 'package:rig_master/services/tone_engine_service.dart';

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
  });
}
