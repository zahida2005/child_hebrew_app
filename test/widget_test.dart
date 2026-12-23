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

  final iconsFile = File(
    '/opt/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (iconsFile.existsSync()) {
    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(
        iconsFile.readAsBytes().then((b) => ByteData.view(b.buffer)),
      );
    await iconLoader.load();
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SoundService.instance.disableForTesting();
    await _loadAppFontsForTest();
  });

  test('All 27 letters, 81 words, and bundled MP3 audio files exist', () {
    expect(kHebrewLetters.length, 27);
    expect(kHebrewLetters.where((l) => !l.isFinal).length, 22);
    expect(kHebrewLetters.where((l) => l.isFinal).length, 5);

    for (final letter in kHebrewLetters) {
      expect(letter.words.length, 3, reason: '3 words for ${letter.id}');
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
      for (final word in letter.words) {
        expect(
          File('assets/${word.audioAsset}').existsSync(),
          isTrue,
          reason: 'Missing word MP3 for ${word.id}',
        );
      }
    }
  });

  test('Hebrew Nikud grapheme-cluster highlight preserves vowel marks', () {
    final arye = kHebrewLetters.first.words.first; // אַרְיֵה
    final parts = arye.splitForHighlight(highlightLast: false);
    expect(parts.before, isEmpty);
    expect(parts.highlighted, 'אַ');
    expect(parts.after, 'רְיֵה');

    final melech = kHebrewLetters[22].words.first; // מֶלֶךְ
    final finalParts = melech.splitForHighlight(highlightLast: true);
    expect(finalParts.before, 'מֶלֶ');
    expect(finalParts.highlighted, 'ךְ');
    expect(finalParts.after, isEmpty);
  });

  testWidgets('Home screen, Print/Cursive switch, tracing canvas, and game work',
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
    expect(find.text('אָלֶף'), findsOneWidget);
    expect(find.text('3/27'), findsOneWidget);

    await expectLater(
      find.byType(AlefBetKidsApp),
      matchesGoldenFile('goldens/01_home_print.png'),
    );

    // Toggle to Cursive (כְּתָב)
    await tester.tap(find.text('כְּתָב'));
    await tester.pumpAndSettle();
    expect(appState.scriptMode, ScriptMode.cursiveScript);

    await expectLater(
      find.byType(AlefBetKidsApp),
      matchesGoldenFile('goldens/02_home_cursive.png'),
    );

    // Switch back to Print (דְּפוּס) and open Alef
    await tester.tap(find.text('דְּפוּס'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('אָלֶף'));
    await tester.pumpAndSettle();

    expect(find.byType(LetterDetailScreen), findsOneWidget);
    expect(find.textContaining('מִלִּים שֶׁמַּתְחִילוֹת'), findsOneWidget);

    // Draw finger strokes across the tracing canvas
    final canvasFinder = find.byKey(const Key('tracing_canvas_detector'));
    expect(canvasFinder, findsOneWidget);
    final rect = tester.getRect(canvasFinder);

    final gesture1 = await tester.startGesture(
      Offset(rect.left + rect.width * 0.32, rect.top + rect.height * 0.28),
    );
    for (int i = 1; i <= 10; i++) {
      await gesture1.moveTo(
        Offset(
          rect.left + rect.width * (0.32 + 0.36 * (i / 10)),
          rect.top + rect.height * (0.28 + 0.44 * (i / 10)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture1.up();
    await tester.pump();

    await expectLater(
      find.byType(AlefBetKidsApp),
      matchesGoldenFile('goldens/03_letter_tracing_print.png'),
    );

    // Toggle to Cursive directly inside the letter screen
    await tester.tap(find.text('כְּתָב'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(AlefBetKidsApp),
      matchesGoldenFile('goldens/04_letter_tracing_cursive.png'),
    );

    // Return home and open the Find the Letter audio mini-game
    await tester.tap(find.text('לוּחַ'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('מִשְׂחָק: אֵיפֹה הָאוֹת?'));
    await tester.pumpAndSettle();
    expect(find.text('שְׁמַע שׁוּב'), findsOneWidget);

    await expectLater(
      find.byType(AlefBetKidsApp),
      matchesGoldenFile('goldens/05_find_letter_game.png'),
    );
  });
}
