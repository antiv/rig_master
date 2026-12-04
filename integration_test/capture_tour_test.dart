import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rig_master/main.dart';
import 'package:rig_master/services/i18n_service.dart';
import 'package:rig_master/services/storage_service.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> saveShot(String name) async {
    final bytes = await binding.takeScreenshot(name);
    File('/tmp/$name.png').writeAsBytesSync(bytes);
    // Also save to /tmp/screens/ if exists
    final dir = Directory('/tmp/rig_screens');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    File('/tmp/rig_screens/$name.png').writeAsBytesSync(bytes);
  }

  testWidgets('Tour kroz sve nove ekrane i vizarde RigMaster-a', (tester) async {
    // 1. Inicijalizacija
    await I18nService.instance.init();
    await I18nService.instance.setLanguage(AppLanguage.sr);
    final storage = StorageService();
    await storage.saveUserGear([]);
    await storage.savePresets([]);

    await tester.pumpWidget(const RigMasterApp());
    await tester.pumpAndSettle();

    // Otvaranje Moja oprema (Garaža)
    final gearTab = find.byType(NavigationDestination).at(1);
    await tester.tap(gearTab);
    await tester.pumpAndSettle();
    await saveShot('01_garage_empty');

    // 2. Klik na "+ Dodaj" za instrumente -> Korak 1 Wizarda
    final addGuitarBtn = find.text('Dodaj (Gitare)');
    await tester.tap(addGuitarBtn);
    await tester.pumpAndSettle();
    await saveShot('02_wizard_step1_instruments');

    // Korak 2 za Električne gitare (Strat, Tele, LP, SG, Superstrat...)
    await tester.tap(find.text('Električna gitara'));
    await tester.pumpAndSettle();
    await saveShot('02c_wizard_step2_electric_guitars');
    await tester.tap(find.text('Nazad'));
    await tester.pumpAndSettle();

    // Skroluj da se vidi i Ukulele u koraku 1
    final ukeFinder = find.text('Ukulele');
    await tester.scrollUntilVisible(ukeFinder, 120, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await saveShot('02b_wizard_step1_instruments_scrolled');

    // 3. Korak 2 za Klasične gitare
    await tester.scrollUntilVisible(find.text('Klasična gitara (Najlonske žice)'), -120, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Klasična gitara (Najlonske žice)'));
    await tester.pumpAndSettle();
    await saveShot('03_wizard_step2_classical');

    // 4. Korak 3 za Klasične gitare (Standardna akustična)
    await tester.tap(find.text('Standardna klasična (Akustična)'));
    await tester.pumpAndSettle();
    await saveShot('04_wizard_step3_classical_models');

    // Dodajemo Yamaha C40
    final addC40 = find.descendant(
      of: find.byType(ListTile),
      matching: find.text('Dodaj'),
    ).first;
    await tester.tap(addC40);
    await tester.pumpAndSettle();

    // Vratimo se nazad do koraka 1
    final backBtn = find.text('Nazad');
    await tester.tap(backBtn);
    await tester.pumpAndSettle();
    await tester.tap(backBtn);
    await tester.pumpAndSettle();

    // 5. Bas gitare -> Korak 2
    await tester.tap(find.text('Bas gitara'));
    await tester.pumpAndSettle();
    await saveShot('05_wizard_step2_bass');

    // Korak 3 za Precision Bass
    await tester.tap(find.text('Precision Bass (P-Bass / PJ)'));
    await tester.pumpAndSettle();
    await saveShot('05b_wizard_step3_pbass');

    // Dodaj No-Name Bas
    await tester.tap(find.text('Dodaj No-Name'));
    await tester.pumpAndSettle();

    // Nazad do koraka 1
    await tester.tap(find.text('Nazad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nazad'));
    await tester.pumpAndSettle();

    // 6. Ukulele -> Korak 2
    await tester.scrollUntilVisible(find.text('Ukulele'), 120, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Ukulele'));
    await tester.pumpAndSettle();
    await saveShot('06_wizard_step2_ukulele');

    // Korak 3 za Ozvučeni Ukulele
    await tester.tap(find.text('Ozvučeni Ukulele (Sa Preampom)'));
    await tester.pumpAndSettle();
    await saveShot('06b_wizard_step3_electro_ukulele');

    // Zatvori modal za gitare
    Navigator.of(tester.element(find.text('KORAK 3/3 • IZABERI MODEL ILI NO-NAME'))).pop();
    await tester.pumpAndSettle();

    // 7. Pojačala -> Korak 1
    final addAmpBtn = find.text('Dodaj (Pojačala)');
    await tester.scrollUntilVisible(addAmpBtn, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(addAmpBtn);
    await tester.pumpAndSettle();
    await saveShot('07_wizard_step1_amps');

    // Skroluj za Akustična i Bas pojačala u Koraku 1
    final bassAmpType = find.text('Bas pojačalo');
    await tester.scrollUntilVisible(bassAmpType, 120, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await saveShot('07b_wizard_step1_amps_scrolled');

    // 8. Akustično pojačalo -> Korak 2
    await tester.scrollUntilVisible(find.text('Akustično pojačalo'), -120, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Akustično pojačalo'));
    await tester.pumpAndSettle();
    await saveShot('08_wizard_step2_acoustic_amps');

    // Korak 3 za Akustična pojačala
    await tester.tap(find.text('Fishman & Boss Acoustic'));
    await tester.pumpAndSettle();
    await saveShot('08b_wizard_step3_fishman');

    // Dodaj Fishman
    final addFishman = find.descendant(
      of: find.byType(ListTile),
      matching: find.text('Dodaj'),
    ).first;
    await tester.tap(addFishman);
    await tester.pumpAndSettle();

    // Nazad pa u Bas pojačalo
    await tester.tap(find.text('Nazad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nazad'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Bas pojačalo'), 120, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Bas pojačalo'));
    await tester.pumpAndSettle();
    await saveShot('09_wizard_step2_bass_amps');

    // Korak 3 Bas pojačalo
    await tester.tap(find.text('Ampeg & Fender Rumble'));
    await tester.pumpAndSettle();
    await saveShot('09b_wizard_step3_ampeg');

    // Dodaj Ampeg
    final addAmpeg = find.descendant(
      of: find.byType(ListTile),
      matching: find.text('Dodaj'),
    ).first;
    await tester.tap(addAmpeg);
    await tester.pumpAndSettle();

    // Zatvori modal za pojačala
    Navigator.of(tester.element(find.text('KORAK 3/3 • IZABERI MODEL ILI NO-NAME'))).pop();
    await tester.pumpAndSettle();

    // 10. Proveri Popunjenu Garažu sa novim instrumentima i pojačalima
    await saveShot('10_garage_populated');
  });
}