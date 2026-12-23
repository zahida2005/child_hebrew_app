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
          expect(
            File('assets/$lPath').existsSync(),
            isTrue,
            reason: 'Missing $profile letter MP3: $lPath',
          );
          expect(
            File('assets/$qPath').existsSync(),
            isTrue,
            reason: 'Missing $profile question MP3: $qPath',
          );

          for (final variant in letter.variants) {
            expect(variant.forms.length, greaterThanOrEqualTo(5));
            for (final form in variant.forms) {
              final sPath = SoundService.instance.resolveAssetForVoice(
                form.syllableAudioAsset,
                profile,
              );
              expect(
                File('assets/$sPath').existsSync(),
                isTrue,
                reason: 'Missing $profile syllable MP3: $sPath',
              );
              for (final word in form.words) {
                final wPath = SoundService.instance.resolveAssetForVoice(
                  word.audioAsset,
                  profile,
                );
                expect(
                  File('assets/$wPath').existsSync(),
                  isTrue,
                  reason: 'Missing $profile word MP3: $wPath',
                );
              }
            }
          }
        }
      }
    },
  );

  test('Hebrew Nikud grapheme-cluster highlight works for start, rafe, and final', () {
    final arye = kHebrewLetters.first.words.first; // אַרְיֵה
    final parts = arye.splitForHighlight(highlightLast: false);
    expect(parts.before, isEmpty);
    expect(parts.highlighted, 'אַ');
    expect(parts.after, 'רְיֵה');

    final betLetter = kHebrewLetters[1];
    final lavan = betLetter.variants[1].forms.first.words.first; // לָבָן
    final rafeParts = lavan.splitForHighlight(highlightLast: false);
    expect(rafeParts.before, 'לָ');
    expect(rafeParts.highlighted, 'בָ');
    expect(rafeParts.after, 'ן');

    final melech = kHebrewLetters[22].words.first; // מֶלֶךְ
    final finalParts = melech.splitForHighlight(highlightLast: true);
    expect(finalParts.before, 'מֶלֶ');
    expect(finalParts.highlighted, 'ךְ');
    expect(finalParts.after, isEmpty);
  });

  testWidgets(
    'Bravo respects configurable threshold percentage and only triggers after finger lifts',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      int bravoCount = 0;
      final letterHe = kHebrewLetters[4]; // ה

      await tester.runAsync(() async {
        await tester.pumpWidget(
          MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: SizedBox(
                  width: 360,
                  height: 360,
                  child: LetterTracingBoard(
                    letter: letterHe,
                    scriptMode: ScriptMode.printScript,
                    bravoFillThreshold: 0.85,
                    onSpeakLetter: () {},
                    onCompletedTrace: () => bravoCount++,
                  ),
                ),
              ),
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();

      final canvasFinder = find.byKey(const Key('tracing_canvas_detector'));
      final rect = tester.getRect(canvasFinder);

      // Partial stroke must not trigger Bravo
      final partialGesture = await tester.startGesture(
        Offset(rect.left + rect.width * 0.25, rect.top + rect.height * 0.28),
      );
      for (double x = 0.25; x <= 0.76; x += 0.04) {
        await partialGesture.moveTo(
          Offset(rect.left + rect.width * x, rect.top + rect.height * 0.28),
        );
        await tester.pump(const Duration(milliseconds: 8));
      }
      await partialGesture.up();
      await tester.pump();
      expect(bravoCount, 0);

      // Complete fill + finger lift triggers Bravo
      final fullGesture = await tester.startGesture(
        Offset(rect.left + rect.width * 0.18, rect.top + rect.height * 0.20),
      );
      for (double y = 0.20; y <= 0.82; y += 0.05) {
        for (double x = 0.18; x <= 0.82; x += 0.04) {
          await fullGesture.moveTo(
            Offset(rect.left + rect.width * x, rect.top + rect.height * y),
          );
          await tester.pump(const Duration(milliseconds: 3));
        }
      }
      expect(bravoCount, 0);
      await fullGesture.up();
      await tester.pump();

      expect(bravoCount, 1);
      expect(find.text('כָּל הַכָּבוֹד! ⭐'), findsOneWidget);
    },
  );

  testWidgets(
    'Right-side Settings button opens Settings with Bravo %, Voice, Colors, Script A/B, and About Zahi David 1.0.0',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(412, 892);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final appState = AppStateController();
      await appState.load();

      await tester.pumpWidget(AlefBetKidsApp(appState: appState));
      await tester.pumpAndSettle();

      // Verify right-side Settings button exists and is positioned on the right side (dx > 200)
      final settingsBtn = find.byKey(const Key('open_settings_button'));
      expect(settingsBtn, findsOneWidget);
      expect(tester.getCenter(settingsBtn).dx, greaterThan(300));

      await tester.tap(settingsBtn);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);

      // Adjust Bravo % down by 5% via - button
      await tester.tap(find.byIcon(Icons.remove_rounded));
      await tester.pumpAndSettle();
      expect(appState.bravoPercent, 80);
      expect(find.text('80%'), findsOneWidget);

      // Switch Hebrew Script to כתב ב׳ (Cursive)
      await tester.tap(find.text('כְּתָב ב׳ (כְּתָב יָד)'));
      await tester.pumpAndSettle();
      expect(appState.scriptMode, ScriptMode.cursiveScript);

      // Switch Voice to Man (גֶּבֶר) and Child (יֶלֶד)
      await tester.tap(find.text('גֶּבֶר'));
      await tester.pumpAndSettle();
      expect(appState.voiceProfile, VoiceProfile.man);

      await tester.tap(find.text('יֶלֶד'));
      await tester.pumpAndSettle();
      expect(appState.voiceProfile, VoiceProfile.child);

      // Change Background Color to שָׁמַיִם
      await tester.tap(find.text('שָׁמַיִם'));
      await tester.pumpAndSettle();
      expect(appState.backgroundColorIndex, 1);

      // Scroll down to verify About section (Owner: Zahi David, Version: 1.0.0)
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.text('Owner: Zahi David'), findsOneWidget);
      expect(find.text('Version: 1.0.0'), findsOneWidget);

      // Return Home and open Bet to verify Nikud strip
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      await tester.tap(find.text('בֵּית'));
      await tester.pumpAndSettle();
      expect(find.byType(LetterDetailScreen), findsOneWidget);
      expect(find.byKey(const Key('letter_open_settings_button')), findsOneWidget);
    },
  );
}
