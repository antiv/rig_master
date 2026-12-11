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
import 'package:rig_master/services/tone_engine_service.dart';
import 'package:rig_master/theme.dart';
import 'package:rig_master/widgets/rotary_knob.dart';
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

  testWidgets('v1.3.0 E2E on iOS Simulator: Modelers, Setlists, Gig Mode & Rig Card', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await I18nService.instance.setLanguage(AppLanguage.sr);

    // 1. Seed garage with new digital modelers + guitars + pedals
    final storage = StorageService();
    final engine = ToneEngineService();
    final seededGear = [
      kBuiltInGearCatalog.firstWhere((g) => g.id == 'gtr_fender_strat_sss'),
      kBuiltInGearCatalog.firstWhere((g) => g.id == 'gtr_gibson_les_paul'),
      kBuiltInGearCatalog.firstWhere((g) => g.id == 'amp_positive_grid_spark_2'),
      kBuiltInGearCatalog.firstWhere((g) => g.id == 'pdl_boss_gx100'),
      kBuiltInGearCatalog.firstWhere((g) => g.id == 'pdl_ibanez_ts9'),
    ];
    await storage.saveUserGear(seededGear);

    final guitars = seededGear.where((g) => g.category == GearCategory.guitar).toList();
    final amps = seededGear.where((g) => g.category == GearCategory.amp).toList();
    final pedals = seededGear.where((g) => g.category == GearCategory.pedal).toList();

    final p1 = engine.buildAlgorithmicPreset(
      songQuery: 'Pink Floyd - Comfortably Numb',
      guitars: guitars,
      amps: amps,
      pedals: pedals,
    ).copyWith(userNotes: 'Neck pickup za uvod, boost na solo.');
    final p2 = engine.buildAlgorithmicPreset(
      songQuery: 'Metallica - Enter Sandman',
      guitars: guitars,
      amps: amps,
      pedals: pedals,
    );
    await storage.savePresets([p1, p2]);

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

    // 2. Open Saved tab -> switch to Setlists
    await tester.tap(find.byIcon(LucideIcons.bookmark));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('saved_subtab_setlists')), findsOneWidget);
    await tester.tap(find.byKey(const Key('saved_subtab_setlists')));
    await tester.pumpAndSettle();

    // 3. Create a new Setlist with both songs
    await tester.tap(find.byKey(const Key('new_setlist_btn')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Klub Svirka');
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Comfortably Numb').last);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Enter Sandman').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sačuvaj'));
    await tester.pumpAndSettle();

    expect(find.text('Klub Svirka'), findsOneWidget);
    await _saveShot(rootKey, 'v130_setlists.png');

    // 4. Launch Gig Mode
    await tester.tap(find.text('Gig Mode'));
    await tester.pumpAndSettle();

    expect(find.text('Gig Mode • 1 / 2'), findsOneWidget);
    expect(find.text('Neck pickup za uvod, boost na solo.'), findsOneWidget);
    expect(find.textContaining('Enter Sandman'), findsOneWidget);
    expect(find.byType(RotaryKnob), findsWidgets);
    await _saveShot(rootKey, 'v130_gig_mode.png');

    // Advance to Song 2
    await tester.tap(find.text('Sledeća'));
    await tester.pumpAndSettle();

    expect(find.text('Gig Mode • 2 / 2'), findsOneWidget);
    expect(find.text('Kraj setliste'), findsOneWidget);

    // 5. Open Full Knobs (PresetDetailScreen) -> Open Visual Rig Card Share Sheet
    await tester.tap(find.text('Svi potenciometri'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(LucideIcons.share2));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Podeli Rig Karticu (Slika)'));
    await tester.pumpAndSettle();

    expect(find.text('Pregled Rig Kartice'), findsOneWidget);
    expect(find.text('RIGMASTER'), findsOneWidget);
    expect(find.text('Podeli PNG sliku'), findsOneWidget);
    expect(find.byType(RotaryKnob), findsWidgets);
    await _saveShot(rootKey, 'v130_rig_card.png');
  });
}
