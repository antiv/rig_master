import 'package:flutter_test/flutter_test.dart';
import 'package:rig_master/constants/gear_catalog.dart';
import 'package:rig_master/models/gear_item.dart';
import 'package:rig_master/models/rig_preset.dart';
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
  });
}
