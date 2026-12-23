import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alef_bet_kids/data/hebrew_curriculum.dart';
import 'package:alef_bet_kids/main.dart';
import 'package:alef_bet_kids/screens/letter_detail_screen.dart';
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

  test('All 27 letters have full Nikud pronunciation forms and bundled MP3 files', () {
    expect(kHebrewLetters.length, 27);
    expect(kHebrewLetters.where((l) => !l.isFinal).length, 22);
    expect(kHebrewLetters.where((l) => l.isFinal).length, 5);

    // Verify dual-pronunciation letters (ב, כ, פ, ש) have 2 variants
    final dualIds = {'02_bet', '11_kaf', '17_pe', '21_shin'};
    for (final letter in kHebrewLetters) {
      if (dualIds.contains(letter.id)) {
        expect(letter.variants.length, 2, reason: 'Dual variants for ${letter.id}');
      } else {
        expect(letter.variants.length, 1);
      }

      expect(
        File('assets/${letter.letterAudioAsset}').existsSync(),
        isTrue,
        reason: 'Missing letter MP3 for ${letter.id}',
      );
      expect(
        File('assets/${letter.whereAudioAsset}').existsSync(),
        isTrue,
        reason: 'Missing question MP3 for ${letter.id}',
      );

      for (final variant in letter.variants) {
        expect(
          variant.forms.length,
          greaterThanOrEqualTo(5),
          reason: 'At least 5 Nikud forms for ${letter.id} (${variant.id})',
        );
        for (final form in variant.forms) {
          expect(form.words, isNotEmpty);
          expect(
            File('assets/${form.syllableAudioAsset}').existsSync(),
            isTrue,
            reason: 'Missing syllable MP3: ${form.syllableAudioAsset}',
          );
          for (final word in form.words) {
            expect(
              File('assets/${word.audioAsset}').existsSync(),
              isTrue,
              reason: 'Missing word MP3 for ${word.id}',
            );
          }
        }
      }
    }
  });

  test('Hebrew Nikud grapheme-cluster highlight works for start, middle rafe, and final letters', () {
    final arye = kHebrewLetters.first.words.first; // אַרְיֵה
    final parts = arye.splitForHighlight(highlightLast: false);
    expect(parts.before, isEmpty);
    expect(parts.highlighted, 'אַ');
    expect(parts.after, 'רְיֵה');

    // Rafe ב inside לָבָן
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
    'Bravo requires >=85% letter fill across all parts and only triggers after finger lifts',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      int bravoCount = 0;
      final letterHe = kHebrewLetters[4]; // ה (two disconnected strokes)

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

      // 1. Draw ONLY the top/right arch of ה (leaving the detached bottom-left leg unpainted!)
      final partialGesture = await tester.startGesture(
        Offset(rect.left + rect.width * 0.25, rect.top + rect.height * 0.28),
      );
      for (double x = 0.25; x <= 0.76; x += 0.03) {
        await partialGesture.moveTo(
          Offset(rect.left + rect.width * x, rect.top + rect.height * 0.28),
        );
        await tester.pump(const Duration(milliseconds: 8));
      }
      for (double y = 0.28; y <= 0.76; y += 0.03) {
        await partialGesture.moveTo(
          Offset(rect.left + rect.width * 0.72, rect.top + rect.height * y),
        );
        await tester.pump(const Duration(milliseconds: 8));
      }
      await partialGesture.up();
      await tester.pump();

      expect(bravoCount, 0);
      expect(find.text('כָּל הַכָּבוֹד! ⭐'), findsNothing);

      // 2. Sweep completely over >=85% of the entire glyph area, keeping finger DOWN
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

      // 3. Lift finger -> Bravo MUST fire now!
      await fullGesture.up();
      await tester.pump();

      expect(bravoCount, 1);
      expect(find.text('כָּל הַכָּבוֹד! ⭐'), findsOneWidget);
    },
  );

  testWidgets('Nikud pronunciation selector, Rafe toggle, full gallery, and game work',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'starred_letters_v1': ['01_alef', '02_bet', '03_gimel'],
    });
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final appState = AppStateController();
    await appState.load();

    await tester.pumpWidget(AlefBetKidsApp(appState: appState));
    await tester.pumpAndSettle();

    expect(find.text('גַּן הָאָלֶף־בֵּית'), findsOneWidget);

    // Open Bet (בֵּית) to test both Dagesh/Rafe variants and Nikud chips
    await tester.tap(find.text('בֵּית'));
    await tester.pumpAndSettle();

    expect(find.byType(LetterDetailScreen), findsOneWidget);
    expect(find.text('בּ דְּגוּשָׁה'), findsOneWidget);
    expect(find.text('ב רְפוּיָה'), findsOneWidget);

    // Switch Nikud chip to Chirik (חִירִיק -> בִּ)
    await tester.tap(find.text('חִירִיק'));
    await tester.pumpAndSettle();

    // Switch variant to Rafe (ב רְפוּיָה)
    await tester.tap(find.text('ב רְפוּיָה'));
    await tester.pumpAndSettle();

    // Open full Nikud gallery sheet ("כָּל הַנִּיקּוּד")
    await tester.tap(find.text('כָּל הַנִּיקּוּד'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('כָּל צוּרוֹת הַנִּיקּוּד וְהַהֲגִיָּה'),
      findsOneWidget,
    );
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    // Return home and open the Find the Letter audio mini-game
    await tester.tap(find.text('לוּחַ'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('מִשְׂחָק: אֵיפֹה הָאוֹת?'));
    await tester.pumpAndSettle();
    expect(find.text('שְׁמַע שׁוּב'), findsOneWidget);
  });
}
