import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rig_master/constants/gear_catalog.dart';
import 'package:rig_master/screens/home_screen.dart';
import 'package:rig_master/services/i18n_service.dart';
import 'package:rig_master/services/storage_service.dart';
import 'package:rig_master/services/tone_engine_service.dart';
import 'package:rig_master/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _outDir = String.fromEnvironment('SCREENSHOT_OUT_DIR');

Future<void> _saveShot(GlobalKey rootKey, String filename) async {
  if (_outDir.isEmpty) return;
  final dir = Directory(_outDir);
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }
  final boundary =
      rootKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 2.0);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File('$_outDir/$filename');
  await file.writeAsBytes(bytes!.buffer.asUint8List(), flush: true);
}

Future<void> _scrollTo(
  WidgetTester tester,
  Finder finder,
  Finder scrollable, {
  double delta = 200,
}) async {
  await tester.scrollUntilVisible(finder, delta, scrollable: scrollable);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Gear Availability & Per-Query Selection E2E on iOS Simulator',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await I18nService.instance.setLanguage(AppLanguage.sr);
      ToneEngineService.clearLlmCache();

      final storage = StorageService();
      final starterGear = defaultStarterGear();
      await storage.saveUserGear(starterGear);

      String? capturedPrompt;
      ToneEngineService.debugLlmTransport = (prompt) async {
        capturedPrompt = prompt;
        return null; // koristi lokalni algoritam za deterministički E2E test
      };

      final rootKey = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: rootKey,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildRigTheme(),
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Otvori Moja oprema i privremeno isključi Boss DS-1 sa napomenom
      await tester.tap(find.text('Moja oprema'));
      await tester.pumpAndSettle();

      final ds1Toggle = find.byKey(const Key('gear_toggle_pdl_boss_ds1'));
      await _scrollTo(tester, ds1Toggle, find.byType(Scrollable).first);
      await tester.tap(ds1Toggle);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('disable_gear_note_field')),
        'Pozajmio Marku',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('disable_gear_confirm_btn')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Pozajmio Marku'), findsOneWidget);
      await _saveShot(rootKey, '01_garage_disabled.png');

      // 2. Vrati se na Predlog tona -> vidi se indikator "1 isključeno" i neupadljivi red
      await tester.tap(find.text('Predlog tona'));
      await tester.pumpAndSettle();

      expect(find.text('1 isključeno'), findsOneWidget);
      expect(find.byKey(const Key('query_gear_selector_bar')), findsOneWidget);
      expect(find.textContaining('Sva aktivna oprema'), findsOneWidget);
      await _saveShot(rootKey, '02_dialer_default.png');

      // 3. Otvori picker za ovaj upit -> isključi Stratocaster za ovu sesiju,
      // proveri da DS-1 nema checkbox i da je u read-only sekciji
      await tester.tap(find.byKey(const Key('query_gear_selector_bar')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('query_gear_option_pdl_boss_ds1')), findsNothing);
      await tester.tap(find.byKey(const Key('query_gear_option_gtr_fender_strat_sss')));
      await tester.pumpAndSettle();
      await _saveShot(rootKey, '03_dialer_picker_top.png');

      final disabledSection = find.byKey(const Key('query_gear_disabled_section'));
      await _scrollTo(tester, disabledSection, find.byType(Scrollable).last);
      expect(disabledSection, findsOneWidget);
      expect(find.text('Pozajmio Marku'), findsOneWidget);
      await _saveShot(rootKey, '04_dialer_picker_disabled.png');

      await tester.tap(find.byKey(const Key('query_gear_apply_btn')));
      await tester.pumpAndSettle();

      // 4. Proveri sužen prikaz i Reset dugme na Dial Tone kartici
      expect(find.textContaining('Za ovaj upit:'), findsOneWidget);
      expect(find.byKey(const Key('query_gear_reset_btn')), findsOneWidget);
      await _saveShot(rootKey, '05_dialer_filtered.png');

      // 5. Pošalji upit i proveri da Strat i DS-1 nisu poslati
      await tester.enterText(
        find.byType(TextField).first,
        'Pink Floyd - Comfortably Numb',
      );
      await tester.pumpAndSettle();
      // Zatvori iOS tastaturu pre klika na Dial Tone dugme
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton).first);
      await tester.pumpAndSettle();

      expect(capturedPrompt, isNotNull);
      expect(capturedPrompt, isNot(contains('gtr_fender_strat_sss')));
      expect(capturedPrompt, isNot(contains('pdl_boss_ds1')));
      expect(capturedPrompt, contains('gtr_kramer_assault_fr'));
      await _saveShot(rootKey, '06_preset_result.png');

      // 6. Vrati se nazad, klikni Reset i ponovo uključi DS-1 u Moja oprema
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('query_gear_reset_btn')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Sva aktivna oprema'), findsOneWidget);

      await tester.tap(find.text('Moja oprema'));
      await tester.pumpAndSettle();
      final enableBtn = find.byKey(const Key('gear_enable_btn_pdl_boss_ds1'));
      await _scrollTo(tester, enableBtn, find.byType(Scrollable).first);
      await tester.tap(enableBtn);
      await tester.pumpAndSettle();
      expect(find.textContaining('Pozajmio Marku'), findsNothing);

      ToneEngineService.debugLlmTransport = null;
    },
  );
}
