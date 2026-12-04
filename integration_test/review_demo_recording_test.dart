import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rig_master/constants/gear_catalog.dart';
import 'package:rig_master/main.dart';
import 'package:rig_master/models/gear_item.dart';
import 'package:rig_master/models/rig_preset.dart';
import 'package:rig_master/services/i18n_service.dart';
import 'package:rig_master/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Apple Review Demo Flow Recording', (tester) async {
    // Force English language for Apple review team
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('rig_master_app_language_v1', 'en');
    await I18nService.instance.init();
    await I18nService.instance.setLanguage(AppLanguage.en);

    final storage = StorageService();
    final catalog = kBuiltInGearCatalog;

    final gear = [
      catalog.firstWhere((g) => g.id == 'gtr_fender_strat_sss'),
      catalog.firstWhere((g) => g.id == 'gtr_gibson_les_paul'),
      catalog.firstWhere((g) => g.id == 'gtr_martin_d28_acoustic'),
      catalog.firstWhere((g) => g.id == 'amp_marshall_jcm800'),
      catalog.firstWhere((g) => g.id == 'amp_fender_twin_deluxe'),
      catalog.firstWhere((g) => g.id == 'pdl_ibanez_ts9'),
      catalog.firstWhere((g) => g.id == 'pdl_boss_ds1'),
      catalog.firstWhere((g) => g.id == 'pdl_ehx_big_muff'),
      catalog.firstWhere((g) => g.id == 'pdl_boss_dd8'),
    ];
    await storage.saveUserGear(gear);

    final p1 = SongRigPreset(
      id: 'preset_pink_floyd_numb',
      songTitle: 'Comfortably Numb',
      artist: 'Pink Floyd',
      genreOrVibe: 'Classic Rock / Progressive',
      tuning: 'E Standard',
      tempoBpm: 63,
      timeSignature: '4/4',
      whyThisGear:
          "Selected from your collection: Fender Stratocaster (SSS) paired with Marshall JCM800 2203, Ibanez TS9 Tube Screamer, and Boss DD-8 Digital Delay. Gilmour's tone is built on a clean, powerful amp foundation, with smooth violin-like sustain provided by overdrive/distortion and analog-voiced digital delay (~440ms).",
      gainStagingStrategy:
          'The Marshall JCM800 delivers warm tube punch in preamp and power stages. The TS9 acts as a mid-boost into the amp front end. Set for bedroom volume: master volume moderated, pedals providing front-end saturation, with EQ tailored to keep low-end clarity.',
      playingTips:
          'Use wide, controlled 1 and 1.5-step bends with slow vibrato at note peaks. Use neck pickup for first solo with smoother drive; switch to bridge pickup for the outro solo with full sustain and delay.',
      signalChain: [
        'Fender Stratocaster (SSS)',
        'Ibanez TS9 Tube Screamer',
        'Marshall JCM800 2203 (Input)',
        'Boss DD-8 Digital Delay (FX Loop)',
      ],
      sections: [
        SongSectionPreset(
          sectionName: 'Clean / Verse (Arpeggio)',
          description: 'Spacious clean tone with subtle compression and gentle delay.',
          guitarSetup: const GearSetup(
            gearId: 'gtr_fender_strat_sss',
            gearName: 'Fender Stratocaster (SSS)',
            category: GearCategory.guitar,
            subType: 'Single-Coil (SSS)',
            settings: [
              ControlSetting(controlId: 'c1', label: 'Volume', type: ControlType.knob, numericValue: 10.0),
              ControlSetting(controlId: 'c2', label: 'Tone', type: ControlType.knob, numericValue: 8.5),
              ControlSetting(controlId: 'c3', label: 'Pickup', type: ControlType.selector, selectedOption: 'Neck / Middle (Pos 4)'),
            ],
            tip: 'Position 4 provides iconic chime and hollow Strat tone.',
          ),
          ampSetup: const GearSetup(
            gearId: 'amp_marshall_jcm800',
            gearName: 'Marshall JCM800 2203 / Studio SC20',
            category: GearCategory.amp,
            subType: 'Tube Head (High-Gain British)',
            settings: [
              ControlSetting(controlId: 'a1', label: 'Preamp', type: ControlType.knob, numericValue: 3.5),
              ControlSetting(controlId: 'a2', label: 'Master', type: ControlType.knob, numericValue: 2.0),
              ControlSetting(controlId: 'a3', label: 'Bass', type: ControlType.knob, numericValue: 6.0),
              ControlSetting(controlId: 'a4', label: 'Middle', type: ControlType.knob, numericValue: 5.5),
              ControlSetting(controlId: 'a5', label: 'Treble', type: ControlType.knob, numericValue: 5.0),
              ControlSetting(controlId: 'a6', label: 'Presence', type: ControlType.knob, numericValue: 4.5),
            ],
            tip: 'Clean platform setting with headroom for pedals.',
          ),
          pedalSetups: const [
            GearSetup(
              gearId: 'pdl_ibanez_ts9',
              gearName: 'Ibanez TS9 / TS808 Tube Screamer',
              category: GearCategory.pedal,
              subType: 'Classic Overdrive',
              isActive: false,
              placement: SignalPlacement.frontOfAmp,
              settings: [
                ControlSetting(controlId: 'p1', label: 'Drive', type: ControlType.knob, numericValue: 2.0),
                ControlSetting(controlId: 'p2', label: 'Tone', type: ControlType.knob, numericValue: 5.0),
                ControlSetting(controlId: 'p3', label: 'Level', type: ControlType.knob, numericValue: 7.0),
              ],
              tip: 'Bypassed during verse arpeggios.',
            ),
            GearSetup(
              gearId: 'pdl_boss_dd8',
              gearName: 'Boss DD-8 Digital Delay',
              category: GearCategory.pedal,
              subType: 'Digital Delay / Echo',
              isActive: true,
              placement: SignalPlacement.fxLoop,
              settings: [
                ControlSetting(controlId: 'd1', label: 'Time', type: ControlType.knob, numericValue: 4.4),
                ControlSetting(controlId: 'd2', label: 'Feedback', type: ControlType.knob, numericValue: 4.0),
                ControlSetting(controlId: 'd3', label: 'E.Level', type: ControlType.knob, numericValue: 3.5),
                ControlSetting(controlId: 'd4', label: 'Mode', type: ControlType.selector, selectedOption: 'Warm / Analog'),
              ],
              tip: 'Quarter-note delay around 440ms.',
            ),
          ],
        ),
        SongSectionPreset(
          sectionName: 'Outro Solo (Epic Lead)',
          description: 'Sustained singing lead with Tube Screamer driving into ambient delay.',
          guitarSetup: const GearSetup(
            gearId: 'gtr_fender_strat_sss',
            gearName: 'Fender Stratocaster (SSS)',
            category: GearCategory.guitar,
            subType: 'Single-Coil (SSS)',
            settings: [
              ControlSetting(controlId: 'c1', label: 'Volume', type: ControlType.knob, numericValue: 10.0),
              ControlSetting(controlId: 'c2', label: 'Tone', type: ControlType.knob, numericValue: 9.0),
              ControlSetting(controlId: 'c3', label: 'Pickup', type: ControlType.selector, selectedOption: 'Bridge (Pos 1)'),
            ],
            tip: 'Bridge pickup for sharp cut and rich harmonics.',
          ),
          ampSetup: const GearSetup(
            gearId: 'amp_marshall_jcm800',
            gearName: 'Marshall JCM800 2203 / Studio SC20',
            category: GearCategory.amp,
            subType: 'Tube Head (High-Gain British)',
            settings: [
              ControlSetting(controlId: 'a1', label: 'Preamp', type: ControlType.knob, numericValue: 4.5),
              ControlSetting(controlId: 'a2', label: 'Master', type: ControlType.knob, numericValue: 2.5),
              ControlSetting(controlId: 'a3', label: 'Bass', type: ControlType.knob, numericValue: 6.0),
              ControlSetting(controlId: 'a4', label: 'Middle', type: ControlType.knob, numericValue: 6.5),
              ControlSetting(controlId: 'a5', label: 'Treble', type: ControlType.knob, numericValue: 5.5),
              ControlSetting(controlId: 'a6', label: 'Presence', type: ControlType.knob, numericValue: 5.0),
            ],
            tip: 'Pushed into slight breakup to accept overdrive pedal.',
          ),
          pedalSetups: const [
            GearSetup(
              gearId: 'pdl_ibanez_ts9',
              gearName: 'Ibanez TS9 / TS808 Tube Screamer',
              category: GearCategory.pedal,
              subType: 'Classic Overdrive',
              isActive: true,
              placement: SignalPlacement.frontOfAmp,
              settings: [
                ControlSetting(controlId: 'p1', label: 'Drive', type: ControlType.knob, numericValue: 3.5),
                ControlSetting(controlId: 'p2', label: 'Tone', type: ControlType.knob, numericValue: 6.0),
                ControlSetting(controlId: 'p3', label: 'Level', type: ControlType.knob, numericValue: 8.0),
              ],
              tip: 'Active mid-boost pushing preamp tubes into singing sustain.',
            ),
            GearSetup(
              gearId: 'pdl_boss_dd8',
              gearName: 'Boss DD-8 Digital Delay',
              category: GearCategory.pedal,
              subType: 'Digital Delay / Echo',
              isActive: true,
              placement: SignalPlacement.fxLoop,
              settings: [
                ControlSetting(controlId: 'd1', label: 'Time', type: ControlType.knob, numericValue: 4.4),
                ControlSetting(controlId: 'd2', label: 'Feedback', type: ControlType.knob, numericValue: 5.5),
                ControlSetting(controlId: 'd3', label: 'E.Level', type: ControlType.knob, numericValue: 4.5),
                ControlSetting(controlId: 'd4', label: 'Mode', type: ControlType.selector, selectedOption: 'Warm / Analog'),
              ],
              tip: 'Creates wide, cathedral-like atmosphere.',
            ),
          ],
        ),
      ],
      createdAt: DateTime.now(),
      playingEnvironment: PlayingEnvironment.bedroom,
      aiProvider: 'Studio Tone Engine',
      isAiGenerated: false,
    );

    final p2 = SongRigPreset(
      id: 'preset_metallica_sandman',
      songTitle: 'Enter Sandman',
      artist: 'Metallica',
      genreOrVibe: 'Heavy Metal / Thrash',
      tuning: 'E Standard',
      tempoBpm: 123,
      timeSignature: '4/4',
      aiProvider: 'Studio Tone Engine',
      whyThisGear:
          'Gibson Les Paul with high-output bridge humbucker paired with high-gain British amplifier and Boss DS-1 distortion for tight, percussive palm muting.',
      gainStagingStrategy:
          'High gain preamp with scooped mids and tight low-end tracking.',
      playingTips: 'Palm mute low E chug tightly in sync with kick drum.',
      signalChain: [
        'Gibson Les Paul Standard (HH)',
        'Boss DS-1 Distortion',
        'Marshall JCM800 2203 (Input)',
      ],
      sections: [
        SongSectionPreset(
          sectionName: 'Main Riff / Crunch',
          description: 'Heavy scooped wall of sound.',
          guitarSetup: const GearSetup(
            gearId: 'gtr_gibson_les_paul',
            gearName: 'Gibson Les Paul Standard (HH)',
            category: GearCategory.guitar,
            subType: 'Humbucker (HH)',
            settings: [
              ControlSetting(controlId: 'c1', label: 'Volume', type: ControlType.knob, numericValue: 10.0),
              ControlSetting(controlId: 'c2', label: 'Tone', type: ControlType.knob, numericValue: 10.0),
            ],
          ),
          ampSetup: const GearSetup(
            gearId: 'amp_marshall_jcm800',
            gearName: 'Marshall JCM800 2203 / Studio SC20',
            category: GearCategory.amp,
            subType: 'Tube Head (High-Gain British)',
            settings: [
              ControlSetting(controlId: 'a1', label: 'Preamp', type: ControlType.knob, numericValue: 8.0),
              ControlSetting(controlId: 'a2', label: 'Master', type: ControlType.knob, numericValue: 3.0),
              ControlSetting(controlId: 'a3', label: 'Bass', type: ControlType.knob, numericValue: 7.0),
              ControlSetting(controlId: 'a4', label: 'Middle', type: ControlType.knob, numericValue: 3.5),
              ControlSetting(controlId: 'a5', label: 'Treble', type: ControlType.knob, numericValue: 7.5),
            ],
          ),
          pedalSetups: const [],
        ),
      ],
      createdAt: DateTime.now(),
      playingEnvironment: PlayingEnvironment.stageBand,
      isAiGenerated: false,
    );

    await storage.savePresets([p1, p2]);

    // Launch App
    await tester.pumpWidget(const RigMasterApp());
    await tester.pumpAndSettle();

    // Signal that the app UI is fully up and ready for recording
    try {
      File('/tmp/rigmaster_recording_trigger.flag').writeAsStringSync('ready');
    } catch (_) {}

    await Future.delayed(const Duration(seconds: 3));

    // 1. Home / Tone Dialer Flow
    final searchField = find.byType(TextField);
    if (searchField.evaluate().isNotEmpty) {
      await tester.enterText(searchField.first, 'Pink Floyd - Comfortably Numb');
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await Future.delayed(const Duration(seconds: 2));
    }

    // Scroll down to see environment and quick buttons
    final scrollable = find.byType(Scrollable).first;
    await tester.drag(scrollable, const Offset(0, -250));
    await tester.pumpAndSettle();
    await Future.delayed(const Duration(seconds: 2));

    await tester.drag(scrollable, const Offset(0, 250));
    await tester.pumpAndSettle();
    await Future.delayed(const Duration(seconds: 1));

    // 2. Open Saved Presets to view knob details
    final navBar = find.byType(NavigationBar);
    final navDestinations = find.descendant(
      of: navBar,
      matching: find.byType(NavigationDestination),
    );

    // Tab 3: Saved Presets
    await tester.tap(navDestinations.at(2));
    await tester.pumpAndSettle();
    await Future.delayed(const Duration(seconds: 2));

    // Tap first preset (Comfortably Numb)
    final presetCard = find.textContaining('Comfortably Numb');
    if (presetCard.evaluate().isNotEmpty) {
      await tester.tap(presetCard.first);
      await tester.pumpAndSettle();
      await Future.delayed(const Duration(seconds: 2));

      // Switch to Outro Solo section to show rich pedal chain
      final soloChip = find.textContaining('Solo');
      if (soloChip.evaluate().isNotEmpty) {
        await tester.tap(soloChip.first);
        await tester.pumpAndSettle();
        await Future.delayed(const Duration(seconds: 2));
      }

      // Smooth scroll down to show amp and pedal knobs
      final detailScroll = find.byType(Scrollable).first;
      await tester.drag(detailScroll, const Offset(0, -320));
      await tester.pumpAndSettle();
      await Future.delayed(const Duration(seconds: 2));

      await tester.drag(detailScroll, const Offset(0, -320));
      await tester.pumpAndSettle();
      await Future.delayed(const Duration(seconds: 2));

      // Tap Back
      final backBtn = find.byType(BackButton);
      if (backBtn.evaluate().isNotEmpty) {
        await tester.tap(backBtn.first);
        await tester.pumpAndSettle();
        await Future.delayed(const Duration(seconds: 1));
      }
    }

    // 3. Tab 2: My Gear Garage
    await tester.tap(navDestinations.at(1));
    await tester.pumpAndSettle();
    await Future.delayed(const Duration(seconds: 2));

    // Scroll down to showcase guitars, amps, and pedals in garage
    final garageScroll = find.byType(Scrollable).first;
    await tester.drag(garageScroll, const Offset(0, -320));
    await tester.pumpAndSettle();
    await Future.delayed(const Duration(seconds: 2));

    await tester.drag(garageScroll, const Offset(0, -320));
    await tester.pumpAndSettle();
    await Future.delayed(const Duration(seconds: 2));

    await tester.drag(garageScroll, const Offset(0, 640));
    await tester.pumpAndSettle();
    await Future.delayed(const Duration(seconds: 1));

    // 4. Tab 4: Studio Tuner & Metronome
    await tester.tap(navDestinations.at(3));
    await tester.pumpAndSettle();
    await Future.delayed(const Duration(seconds: 3));

    // Tap play reference tone for 1st string
    final playToneBtn = find.textContaining('Play');
    if (playToneBtn.evaluate().isNotEmpty) {
      await tester.tap(playToneBtn.first);
      await tester.pumpAndSettle();
      await Future.delayed(const Duration(seconds: 2));
    }

    // Switch to Metronome
    final metronomeTab = find.text('Metronome');
    if (metronomeTab.evaluate().isNotEmpty) {
      await tester.tap(metronomeTab.first);
      await tester.pumpAndSettle();
      await Future.delayed(const Duration(seconds: 2));

      // Tap Start Metronome
      final startBtn = find.textContaining('START');
      if (startBtn.evaluate().isNotEmpty) {
        await tester.tap(startBtn.first);
        await tester.pumpAndSettle();
        await Future.delayed(const Duration(seconds: 3));

        // Stop Metronome
        final stopBtn = find.textContaining('STOP');
        if (stopBtn.evaluate().isNotEmpty) {
          await tester.tap(stopBtn.first);
          await tester.pumpAndSettle();
          await Future.delayed(const Duration(seconds: 1));
        }
      }
    }

    // Switch back to Home tab to conclude cleanly
    await tester.tap(navDestinations.at(0));
    await tester.pumpAndSettle();
    await Future.delayed(const Duration(seconds: 2));

    try {
      File('/tmp/rigmaster_recording_done.flag').writeAsStringSync('done');
    } catch (_) {}
  });
}
