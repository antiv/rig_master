import 'package:flutter_test/flutter_test.dart';
import 'package:rig_master/constants/gear_catalog.dart';
import 'package:rig_master/models/rig_preset.dart';
import 'package:rig_master/services/i18n_service.dart';
import 'package:rig_master/services/tone_engine_service.dart';

void main() {
  test(
    'ToneEngineService generates preset through MATE AI',
    () async {
    final engine = ToneEngineService();
    final starterGear = defaultStarterGear();

    print('Active provider: ${ToneEngineService.activeConfiguredProviderLabel}');
    expect(ToneEngineService.compactProviderLabel, 'MATE AI');

    final preset = await engine.generatePreset(
      songQuery: 'Pink Floyd - Comfortably Numb',
      availableGear: starterGear,
      environment: PlayingEnvironment.bedroom,
      language: AppLanguage.en,
    );

    print('Received preset for: ${preset.songTitle} by ${preset.artist}');
    print('Why this gear: ${preset.whyThisGear}');
    print('Sections count: ${preset.sections.length}');
    for (final s in preset.sections) {
      print('  Section: ${s.sectionName}');
      print('    Amp: ${s.ampSetup.gearName}');
      print('    Pedals: ${s.pedalSetups.where((p) => p.isActive).map((p) => p.gearName).toList()}');
    }

    expect(preset.isAiGenerated, isTrue);
    expect(preset.aiProvider, 'MATE AI');
    expect(preset.songTitle, isNotEmpty);
    expect(preset.sections, isNotEmpty);
    expect(preset.sections.length, greaterThanOrEqualTo(1));
  },
  timeout: const Timeout(Duration(minutes: 2)),
);
}
