// Postavlja ekrane za store screenshot-ove na svakom jeziku, sa bogatim
// demo podacima (gitare, pojačala, pedale i autentični preseti).
//
// Sam snimak pravi `xcrun simctl io screenshot` sa Mac-a (pravi
// status bar, puna retina rezolucija), pa test i skripta razmenjuju signal preko
// fajlova u SHOT_DIR: test upiše `<ime>.req` i čeka `<ime>.png`.
//
// Ne pokreći direktno — koristi marketing/screenshots/capture_raw.sh.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rig_master/constants/gear_catalog.dart';
import 'package:rig_master/main.dart';
import 'package:rig_master/models/gear_item.dart';
import 'package:rig_master/models/rig_preset.dart';
import 'package:rig_master/services/i18n_service.dart';
import 'package:rig_master/services/storage_service.dart';
import 'package:rig_master/services/tone_engine_service.dart';

const _shotDir = String.fromEnvironment('SHOT_DIR');
const _locales = String.fromEnvironment('LOCALES');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final wanted = _locales.split(',').where((c) => c.isNotEmpty).toSet();

  for (final lang in AppLanguage.values) {
    final code = lang.code;
    if (wanted.isNotEmpty && !wanted.contains(code)) continue;

    testWidgets('store ekrani: $code', (tester) async {
      await I18nService.instance.init();
      await I18nService.instance.setLanguage(lang);

      final storage = StorageService();
      final catalog = kBuiltInGearCatalog;

      final gear = [
        catalog.firstWhere((g) => g.id == 'gtr_fender_strat_sss'),
        catalog.firstWhere((g) => g.id == 'gtr_gibson_les_paul'),
        catalog.firstWhere((g) => g.id == 'gtr_kramer_assault_fr'),
        catalog.firstWhere((g) => g.id == 'amp_marshall_jcm800'),
        catalog.firstWhere((g) => g.id == 'amp_fender_twin_deluxe'),
        catalog.firstWhere((g) => g.id == 'amp_boss_katana'),
        catalog.firstWhere((g) => g.id == 'pdl_ibanez_ts9'),
        catalog.firstWhere((g) => g.id == 'pdl_boss_ds1'),
        catalog.firstWhere((g) => g.id == 'pdl_ehx_big_muff'),
        catalog.firstWhere((g) => g.id == 'pdl_boss_dd8'),
        catalog.firstWhere((g) => g.id == 'pdl_boss_ce2w'),
      ];
      await storage.saveUserGear(gear);

      final engine = ToneEngineService();
      final guitars =
          gear.where((g) => g.category == GearCategory.guitar).toList();
      final amps = gear.where((g) => g.category == GearCategory.amp).toList();
      final pedals =
          gear.where((g) => g.category == GearCategory.pedal).toList();

      final p1 = engine.buildAlgorithmicPreset(
        songQuery: 'Pink Floyd - Comfortably Numb',
        guitars: guitars,
        amps: amps,
        pedals: pedals,
        environment: PlayingEnvironment.bedroom,
      );
      final p2 = engine.buildAlgorithmicPreset(
        songQuery: 'Metallica - Enter Sandman',
        guitars: guitars,
        amps: amps,
        pedals: pedals,
        environment: PlayingEnvironment.stageBand,
      );
      final p3 = engine.buildAlgorithmicPreset(
        songQuery: 'Dire Straits - Sultans of Swing',
        guitars: guitars,
        amps: amps,
        pedals: pedals,
        environment: PlayingEnvironment.bedroom,
      );
      final p4 = engine.buildAlgorithmicPreset(
        songQuery: 'Jimi Hendrix - Little Wing',
        guitars: guitars,
        amps: amps,
        pedals: pedals,
        environment: PlayingEnvironment.studioHeadphones,
      );

      await storage.savePresets([p1, p2, p3, p4]);

      await tester.pumpWidget(const RigMasterApp());
      await _settle(tester);

      // --- Slajd 1: Dialer / Home tab ---
      final searchField = find.byType(TextField);
      if (searchField.evaluate().isNotEmpty) {
        await tester.enterText(
          searchField.first,
          'Pink Floyd - Comfortably Numb',
        );
        await _settle(tester);
      }
      await _shot(tester, '$code/home');

      // --- Slajd 2: Garaža opreme (Gear Garage) ---
      await tester.tap(find.byIcon(LucideIcons.guitar));
      await _settle(tester);
      await _shot(tester, '$code/garage');

      // --- Slajd 3: Katalog opreme (+ Dodaj opremu) ---
      final addBtn = find.byIcon(LucideIcons.plus);
      if (addBtn.evaluate().isNotEmpty) {
        await tester.tap(addBtn.first);
        await _settle(tester);
        await _shot(tester, '$code/catalog');

        final bottomSheet = find.byType(BottomSheet);
        if (bottomSheet.evaluate().isNotEmpty) {
          Navigator.of(tester.element(bottomSheet)).pop();
          await _settle(tester);
        }
      }

      // --- Slajd 4: Sačuvani preseti (Saved Presets) ---
      await tester.tap(find.byIcon(LucideIcons.bookmark));
      await _settle(tester);
      await _shot(tester, '$code/saved');

      // --- Slajd 5 & 6: Potenciometri i kontrole (Preset Detail) ---
      final firstPreset = find.textContaining('Comfortably Numb');
      if (firstPreset.evaluate().isNotEmpty) {
        await tester.tap(firstPreset.first);
        await _settle(tester);

        // Prebaci na solo sekciju radi aktivnih drajv pedala i bogatog prikaza kontrola
        final chips = find.byType(ChoiceChip);
        if (chips.evaluate().isNotEmpty) {
          await tester.tap(chips.last);
          await _settle(tester);
        }

        // --- Slajd 5: Potenciometri pojačala i gitare (Knobs) ---
        final ampIcon = find.byIcon(LucideIcons.speaker);
        await tester.scrollUntilVisible(
          ampIcon,
          250,
          scrollable: find.byType(Scrollable).first,
          maxScrolls: 30,
        );
        await _settle(tester);
        await Scrollable.ensureVisible(
          tester.element(ampIcon.first),
          alignment: 0.10,
        );
        await _settle(tester);
        await _shot(tester, '$code/knobs');

        // --- Slajd 6: Potenciometri pedala u signalnom lancu (Knobs 2) ---
        final pedalIcon = find.byIcon(LucideIcons.slidersHorizontal);
        if (pedalIcon.evaluate().isNotEmpty) {
          await tester.scrollUntilVisible(
            pedalIcon.first,
            250,
            scrollable: find.byType(Scrollable).first,
            maxScrolls: 30,
          );
          await _settle(tester);
          await Scrollable.ensureVisible(
            tester.element(pedalIcon.first),
            alignment: 0.08,
          );
          await _settle(tester);
        }
        await _shot(tester, '$code/knobs2');

        final backBtn = find.byType(BackButton);
        if (backBtn.evaluate().isNotEmpty) {
          await tester.tap(backBtn.first);
          await _settle(tester);
        }
      }

      // --- Slajd 7: Studijski štimer (Tuner) ---
      // 4. tab u donjoj navigaciji
      final navBar = find.byType(NavigationBar);
      final navDestinations = find.descendant(
        of: navBar,
        matching: find.byType(NavigationDestination),
      );
      if (navDestinations.evaluate().length >= 4) {
        await tester.tap(navDestinations.at(3));
        await _settle(tester);
        await _shot(tester, '$code/tuner');

        // --- Slajd 8: Studijski metronom (Metronome) ---
        // Prebaci na tab Metronoma u gornjem switcheru
        final metronomeFinder = find.text(I18nService.instance.metronomeTitle);
        if (metronomeFinder.evaluate().isNotEmpty) {
          await tester.tap(metronomeFinder.first);
          await _settle(tester);
          await _shot(tester, '$code/metronome');
        }
      }

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 10));
    });
  }
}

Future<void> _settle(WidgetTester tester) => tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 10),
    );

Future<void> _shot(WidgetTester tester, String name) async {
  if (_shotDir.isEmpty) return;
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final png = File('$_shotDir/$name.png');
    if (png.existsSync()) png.deleteSync();
    await File('$_shotDir/$name.req').create(recursive: true);
    final deadline = DateTime.now().add(const Duration(seconds: 30));
    while (!png.existsSync()) {
      if (DateTime.now().isAfter(deadline)) {
        throw StateError('Nema snimka za $name — da li radi capture_raw.sh?');
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
  });
}
