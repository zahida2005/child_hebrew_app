import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alef_bet_kids/data/hebrew_curriculum.dart';
import 'package:alef_bet_kids/main.dart';
import 'package:alef_bet_kids/screens/letter_detail_screen.dart';
import 'package:alef_bet_kids/screens/settings_screen.dart';
import 'package:alef_bet_kids/services/app_state_controller.dart';
import 'package:alef_bet_kids/services/sound_service.dart';
import 'package:alef_bet_kids/widgets/letter_tracing_board.dart';
import 'package:alef_bet_kids/widgets/script_mode_switch.dart';

Future<void> _loadAppFontsForTest() async {
  final printLoader = FontLoader('HebrewPrint')
    ..addFont(
      File('assets/fonts/Rubik-Medium.ttf')
          .readAsBytes()
          .then((b) => ByteData.view(b.buffer)),
    )
    ..addFont(
      File('assets/fonts/Rubik-SemiBold.ttf')
          .readAsBytes()
          .then((b) => ByteData.view(b.buffer)),
    );
  await printLoader.load();

  final cursiveLoader = FontLoader('HebrewCursive')
    ..addFont(
      File('assets/fonts/PlaypenHebrew-Regular.ttf')
          .readAsBytes()
          .then((b) => ByteData.view(b.buffer)),
    )
    ..addFont(
      File('assets/fonts/PlaypenHebrew-Bold.ttf')
          .readAsBytes()
          .then((b) => ByteData.view(b.buffer)),
    );
  await cursiveLoader.load();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SoundService.instance.disableForTesting();
    await _loadAppFontsForTest();
  });

  test(
    'All 27 letters have full Nikud forms and Woman/Man/Child MP3 voice files',
    () {
      expect(kHebrewLetters.length, 27);
      expect(kHebrewLetters.where((l) => !l.isFinal).length, 22);
      expect(kHebrewLetters.where((l) => l.isFinal).length, 5);

      for (final profile in VoiceProfile.values) {
        for (final letter in kHebrewLetters) {
          final lPath = SoundService.instance.resolveAssetForVoice(
            letter.letterAudioAsset,
            profile,
          );
          final qPath = SoundService.instance.resolveAssetForVoice(
            letter.whereAudioAsset,
            profile,
          );
          expect(File('assets/$lPath').existsSync(), isTrue);
          expect(File('assets/$qPath').existsSync(), isTrue);

          for (final variant in letter.variants) {
            expect(variant.forms.length, greaterThanOrEqualTo(5));
            for (final form in variant.forms) {
              final sPath = SoundService.instance.resolveAssetForVoice(
                form.syllableAudioAsset,
                profile,
              );
              expect(File('assets/$sPath').existsSync(), isTrue);
              for (final word in form.words) {
                final wPath = SoundService.instance.resolveAssetForVoice(
                  word.audioAsset,
                  profile,
                );
                expect(File('assets/$wPath').existsSync(), isTrue);
              }
            }
          }
        }
      }
    },
  );

  testWidgets(
    'Changing Bravo percentage threshold directly affects whether partial fill triggers Bravo',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      int bravoCount = 0;
      double currentThreshold = 0.85;
      late StateSetter outerSetState;
      final letterBet = kHebrewLetters[1]; // ב

      await tester.runAsync(() async {
        await tester.pumpWidget(
          MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: StatefulBuilder(
                builder: (context, setState) {
                  outerSetState = setState;
                  return Scaffold(
                    body: SizedBox(
                      width: 360,
                      height: 360,
                      child: LetterTracingBoard(
                        letter: letterBet,
                        scriptMode: ScriptMode.printScript,
                        bravoFillThreshold: currentThreshold,
                        onSpeakLetter: () {},
                        onCompletedTrace: () => bravoCount++,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();

      final canvasFinder = find.byKey(const Key('tracing_canvas_detector'));
      final rect = tester.getRect(canvasFinder);

      // Paint ONLY the upper half of ב (y = 0.34..0.54, leaving bottom bar y = 0.62..0.78 unpainted!)
      final partialGesture = await tester.startGesture(
        Offset(rect.left + rect.width * 0.25, rect.top + rect.height * 0.34),
      );
      for (double y = 0.34; y <= 0.54; y += 0.05) {
        for (double x = 0.25; x <= 0.75; x += 0.04) {
          await partialGesture.moveTo(
            Offset(rect.left + rect.width * x, rect.top + rect.height * y),
          );
          await tester.pump(const Duration(milliseconds: 4));
        }
      }
      await partialGesture.up();
      await tester.pump();

      // At 85% threshold, upper-half (~45–55%) fill MUST NOT trigger Bravo
      expect(bravoCount, 0);
      expect(find.text('כָּל הַכָּבוֹד! ⭐'), findsNothing);

      // Lower threshold to 35% (simulating user lowering slider in Settings!)
      outerSetState(() {
        currentThreshold = 0.35;
      });
      await tester.pump();

      // Now that threshold is 35%, the upper-half fill IMMEDIATELY triggers Bravo!
      expect(bravoCount, 1);
      expect(find.text('כָּל הַכָּבוֹד! ⭐'), findsOneWidget);
    },
  );

  testWidgets(
    'Narrow phone with starred letter has zero overflow, no ScriptModeSwitch on write page, and Settings shows 1.0.1',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'starred_letters_v1': ['02_bet'],
      });
      // Test narrow 360dp phone screen with 1.25x Android accessibility font scale!
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.25;
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      final appState = AppStateController();
      await appState.load();

      await tester.pumpWidget(AlefBetKidsApp(appState: appState));
      await tester.pumpAndSettle();

      // Open starred letter בֵּית
      await tester.tap(find.text('בֵּית'));
      await tester.pumpAndSettle();
      expect(find.byType(LetterDetailScreen), findsOneWidget);

      // Verify ScriptModeSwitch is REMOVED from the write-letters page
      expect(find.byType(ScriptModeSwitch), findsNothing);

      // Verify ב, בֵּית, and star all fit cleanly inside top bar without overflow
      final letterPos = tester.getRect(find.text('ב').first);
      final namePos = tester.getRect(find.text('בֵּית'));
      final luhPos = tester.getRect(find.text('לוּחַ'));
      // In RTL, לוּחַ is to the right of the letter badge — verify zero overlap!
      expect(letterPos.right, lessThan(luhPos.left));
      expect(namePos.width, greaterThan(20));

      // Open Settings directly from the write-letters page right-side gear button
      await tester.tap(find.byKey(const Key('letter_open_settings_button')));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      // Lower Bravo % in Settings to 55%
      for (int i = 0; i < 6; i++) {
        await tester.tap(find.byIcon(Icons.remove_rounded));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(appState.bravoPercent, 55);

      // Switch to כתב ב׳ (Cursive) in Settings
      await tester.tap(find.text('כְּתָב ב׳ (כְּתָב יָד)'));
      await tester.pumpAndSettle();
      expect(appState.scriptMode, ScriptMode.cursiveScript);

      // Scroll down to verify About section shows Owner: Zahi David and Version: 1.0.2
      await tester.drag(find.byType(ListView), const Offset(0, -550));
      await tester.pumpAndSettle();
      expect(find.text('Owner: Zahi David'), findsOneWidget);
      expect(find.text('Version: 1.0.2'), findsOneWidget);

      // Return to write-letters page and confirm live "(יַעַד: 55%)" target appears on canvas!
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.textContaining('יַעַד: 55%'), findsOneWidget);
    },
  );
}
