import 'package:flutter_test/flutter_test.dart';
import 'package:rig_master/constants/gear_catalog.dart';
import 'package:rig_master/models/gear_item.dart';
import 'package:rig_master/models/rig_preset.dart';
import 'package:rig_master/services/i18n_service.dart';
import 'package:rig_master/services/tone_engine_service.dart';

void main() {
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
  });
}
