import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rig_master/constants/gear_catalog.dart';
import 'package:rig_master/models/gear_item.dart';
import 'package:rig_master/screens/home_screen.dart';
import 'package:rig_master/services/i18n_service.dart';
import 'package:rig_master/services/storage_service.dart';
import 'package:rig_master/services/store_partner_service.dart';
import 'package:rig_master/services/tone_engine_service.dart';
import 'package:rig_master/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _outDir = String.fromEnvironment('SCREENSHOT_OUT_DIR');

Future<void> _saveShot(GlobalKey rootKey, String filename) async {
  if (_outDir.isEmpty) return;
  final boundary =
      rootKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 2.0);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File('$_outDir/$filename');
  await file.writeAsBytes(bytes!.buffer.asUint8List(), flush: true);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Store Partners Simulator E2E & Screenshots', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await I18nService.instance.setLanguage(AppLanguage.sr);

    // Load demo RS partner config with RSD prices & RIGMASTER5 coupon
    StorePartnerService.instance.resetForTesting();
    StorePartnerService.instance.applyPartnerConfigJson('''
    {
      "schemaVersion": 1,
      "markets": {
        "RS": {
          "storeName": "Partner Shop RS",
          "tagline": "Zvanični partner za Srbiju",
          "couponCode": "RIGMASTER5",
          "couponLabel": "5% popusta",
          "searchUrlTemplate": "https://example-music-shop.rs/pretraga?q={query}",
          "enabled": true,
          "itemOverrides": {
            "pdl_ibanez_ts9": {
              "url": "https://example-music-shop.rs/proizvod/ts9",
              "priceText": "14.990 RSD",
              "inStock": true
            },
            "pdl_boss_dd8": {
              "url": "https://example-music-shop.rs/proizvod/dd8",
              "priceText": "21.490 RSD",
              "inStock": true
            },
            "amp_boss_katana": {
              "url": "https://example-music-shop.rs/proizvod/katana",
              "priceText": "37.900 RSD",
              "inStock": true
            }
          }
        }
      }
    }
    ''');
    await StorePartnerService.instance.setMarketOverride('RS');

    // Seed minimal garage (guitar + amp, NO pedals) so "Upotpuni svoj ton" card triggers
    final storage = StorageService();
    final engine = ToneEngineService();
    final minimalGear = [
      kBuiltInGearCatalog.firstWhere((g) => g.id == 'gtr_fender_strat_sss'),
      kBuiltInGearCatalog.firstWhere((g) => g.id == 'amp_boss_katana'),
    ];
    await storage.saveUserGear(minimalGear);

    final preset = engine.buildAlgorithmicPreset(
      songQuery: 'Pink Floyd - Comfortably Numb',
      guitars: [minimalGear[0]],
      amps: [minimalGear[1]],
      pedals: const [],
    );
    await storage.savePresets([preset]);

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

    // 1. Capture Preset Detail -> scroll down to "Upotpuni svoj ton" card
    await tester.tap(find.byIcon(LucideIcons.bookmark));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Comfortably Numb').first);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Upotpuni svoj ton'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    // Scroll slightly further so full card is cleanly framed
    await tester.drag(find.byType(ListView).first, const Offset(0, -180));
    await tester.pumpAndSettle();

    expect(find.text('Upotpuni svoj ton'), findsOneWidget);
    expect(find.textContaining('RIGMASTER5'), findsOneWidget);
    expect(find.text('14.990 RSD'), findsWidgets);
    await _saveShot(rootKey, 'partners_preset_upgrade.png');

    // Go back to Home
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 2. Open Gear Garage -> Add Gear -> Pedals -> Overdrive -> capture catalog links with RSD price
    await tester.tap(find.byIcon(LucideIcons.guitar));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(LucideIcons.plus).first);
    await tester.pumpAndSettle();

    // Switch to Pedals category in wizard/modal
    final pedalTab = find.text('Pedale');
    if (pedalTab.evaluate().isNotEmpty) {
      await tester.tap(pedalTab.first);
      await tester.pumpAndSettle();
    }
    final odStep = find.textContaining('Overdrive');
    if (odStep.evaluate().isNotEmpty) {
      await tester.tap(odStep.first);
      await tester.pumpAndSettle();
    }
    final tsStep = find.textContaining('Tube Screamer');
    if (tsStep.evaluate().isNotEmpty) {
      await tester.tap(tsStep.first);
      await tester.pumpAndSettle();
    }
    await _saveShot(rootKey, 'partners_catalog_links.png');

    // Close modal
    Navigator.of(tester.element(find.byType(HomeScreen))).pop();
    await tester.pumpAndSettle();

    // 3. Open About sheet -> About tab -> scroll to Market Switcher
    await tester.tap(find.byIcon(LucideIcons.circleHelp).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('O aplikaciji'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Tržište prodavnice opreme'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('Tržište prodavnice opreme'), findsOneWidget);
    expect(find.text('GLOBAL'), findsOneWidget);
    await _saveShot(rootKey, 'partners_about_switcher.png');
  });
}
