import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rig_master/main.dart';
import 'package:rig_master/services/i18n_service.dart';
import 'package:rig_master/services/storage_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Testiranje Wizard-a za nove instrumente i pojacala na simulatoru', (tester) async {
    // 1. Inicijalizacija na srpskom jeziku i prazna garaza
    await I18nService.instance.init();
    await I18nService.instance.setLanguage(AppLanguage.sr);
    final storage = StorageService();
    await storage.saveUserGear([]);
    await storage.savePresets([]);

    await tester.pumpWidget(const RigMasterApp());
    await tester.pumpAndSettle();

    // 2. Provera da se otvorio Home ekran (Rig + Master u AppBar-u)
    expect(find.text('Rig'), findsOneWidget);
    expect(find.text('Master'), findsOneWidget);

    // 3. Prelazak na tab "Moja oprema" (Garaža preko NavigationDestination indeksa 1)
    final gearTab = find.byType(NavigationDestination).at(1);
    expect(gearTab, findsOneWidget);
    await tester.tap(gearTab);
    await tester.pumpAndSettle();

    // 4. Klik na "+ Dodaj" za Gitare/Instrumente
    final addGuitarBtn = find.text('Dodaj (Gitare)');
    expect(addGuitarBtn, findsOneWidget);
    await tester.tap(addGuitarBtn);
    await tester.pumpAndSettle();

    // 5. Provera Koraka 1 Čarobnjaka (Glavne vrste instrumenata)
    expect(find.text('KORAK 1/3 • IZABERI VRSTU INSTRUMENTA'), findsOneWidget);
    expect(find.text('Električna gitara'), findsOneWidget);
    expect(find.text('Akustična gitara (Obična)'), findsOneWidget);
    expect(find.text('Akustična gitara (Ozvučena)'), findsOneWidget);
    expect(find.text('Klasična gitara (Najlonske žice)'), findsOneWidget);

    // Provera da lista u koraku 1 sadrži i Ukulele skrolovanjem do njega
    final ukeFinder = find.text('Ukulele');
    await tester.scrollUntilVisible(ukeFinder, 150, scrollable: find.byType(Scrollable).last);
    expect(ukeFinder, findsOneWidget);

    // Vratimo se na Klasičnu gitaru skrolovanjem na gore
    final classicalFinder = find.text('Klasična gitara (Najlonske žice)');
    await tester.scrollUntilVisible(classicalFinder, -150, scrollable: find.byType(Scrollable).last);
    expect(classicalFinder, findsOneWidget);

    // 6. Testiranje: Izbor "Klasična gitara (Najlonske žice)" -> Korak 2
    await tester.tap(classicalFinder);
    await tester.pumpAndSettle();

    expect(find.text('KORAK 2/3 • IZABERI OBLIK / KONFIGURACIJU'), findsOneWidget);
    expect(find.text('Standardna klasična (Akustična)'), findsOneWidget);
    expect(find.text('Ozvučena klasična / Flamenco'), findsOneWidget);

    // 7. Izbor "Standardna klasična (Akustična)" -> Korak 3
    await tester.tap(find.text('Standardna klasična (Akustična)'));
    await tester.pumpAndSettle();

    expect(find.text('KORAK 3/3 • IZABERI MODEL ILI NO-NAME'), findsOneWidget);
    expect(find.textContaining('No-Name / Kopija'), findsOneWidget);
    expect(find.textContaining('Yamaha C40'), findsOneWidget);

    // 8. Dodavanje Yamaha C40 u opremu (klik na Dugme Dodaj pored Yamaha C40)
    final addC40Btn = find.descendant(
      of: find.byType(ListTile),
      matching: find.text('Dodaj'),
    ).first;
    expect(addC40Btn, findsOneWidget);
    await tester.tap(addC40Btn);
    await tester.pumpAndSettle();

    // Zatvaranje bottom sheeta
    final navigator = Navigator.of(tester.element(find.text('KORAK 3/3 • IZABERI MODEL ILI NO-NAME')));
    navigator.pop();
    await tester.pumpAndSettle();

    // Provera da je Yamaha C40 sada prikazana u Garaži
    expect(find.textContaining('Yamaha C40'), findsOneWidget);

    // 9. Dodavanje Bas gitare kroz Wizard (koristeći TextButton 'Dodaj' u zaglavlju gitara)
    final headerAddGuitar = find.widgetWithText(TextButton, 'Dodaj').first;
    await tester.tap(headerAddGuitar);
    await tester.pumpAndSettle();

    expect(find.text('Bas gitara'), findsOneWidget);
    await tester.tap(find.text('Bas gitara'));
    await tester.pumpAndSettle();

    expect(find.text('Precision Bass (P-Bass / PJ)'), findsOneWidget);
    await tester.tap(find.text('Precision Bass (P-Bass / PJ)'));
    await tester.pumpAndSettle();

    // Test No-Name dugmeta: "Dodaj No-Name"
    final addNoNameBtn = find.text('Dodaj No-Name');
    expect(addNoNameBtn, findsOneWidget);
    await tester.tap(addNoNameBtn);
    await tester.pumpAndSettle();

    // Zatvaranje modala
    final navigator2 = Navigator.of(tester.element(find.text('KORAK 3/3 • IZABERI MODEL ILI NO-NAME')));
    navigator2.pop();
    await tester.pumpAndSettle();

    // 10. Provera dodavanja pojačala: Skrolujemo do "Dodaj (Pojačala)" i kliknemo
    final addAmpBtn = find.text('Dodaj (Pojačala)');
    await tester.scrollUntilVisible(addAmpBtn, 200, scrollable: find.byType(Scrollable).first);
    expect(addAmpBtn, findsOneWidget);
    await tester.tap(addAmpBtn);
    await tester.pumpAndSettle();

    // Provera Koraka 1 za pojačala
    expect(find.text('KORAK 1/3 • IZABERI TIP POJAČALA'), findsOneWidget);
    expect(find.text('Sobno / Modeling pojačalo'), findsOneWidget);
    expect(find.text('Combo pojačalo (Lampaško / Tranzistorsko)'), findsOneWidget);

    // Skrolujemo do "Bas pojačalo"
    final bassAmpFinder = find.text('Bas pojačalo');
    await tester.scrollUntilVisible(bassAmpFinder, 150, scrollable: find.byType(Scrollable).last);
    expect(bassAmpFinder, findsOneWidget);

    // Izbor "Bas pojačalo" -> Korak 2
    await tester.tap(bassAmpFinder);
    await tester.pumpAndSettle();

    expect(find.text('KORAK 2/3 • IZABERI MARKU / KARAKTER'), findsOneWidget);
    expect(find.text('Ampeg & Fender Rumble'), findsOneWidget);

    // Izbor "Ampeg & Fender Rumble" -> Korak 3
    await tester.tap(find.text('Ampeg & Fender Rumble'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Ampeg SVT Classic'), findsOneWidget);
    final addAmpeg = find.descendant(
      of: find.byType(ListTile),
      matching: find.text('Dodaj'),
    ).first;
    expect(addAmpeg, findsOneWidget);
    await tester.tap(addAmpeg);
    await tester.pumpAndSettle();

    final navigator3 = Navigator.of(tester.element(find.text('KORAK 3/3 • IZABERI MODEL ILI NO-NAME')));
    navigator3.pop();
    await tester.pumpAndSettle();

    // 11. Prelazak na Tone Dialer tab
    final dialerTab = find.byType(NavigationDestination).at(0);
    await tester.tap(dialerTab);
    await tester.pumpAndSettle();

    // 12. Traženje tona za klasičnu pesmu
    final songInput = find.byType(TextField);
    await tester.enterText(songInput, 'Romance Anonimo Classical');
    await tester.pumpAndSettle();

    final dialButton = find.widgetWithText(FilledButton, I18nService.instance.dialToneBtn);
    expect(dialButton, findsOneWidget);
    await tester.tap(dialButton);
    await tester.pumpAndSettle();

    // Provera da je otvoren detalj preseta i da je izabrana Yamaha C40
    expect(find.textContaining('Yamaha C40'), findsWidgets);
  });
}
