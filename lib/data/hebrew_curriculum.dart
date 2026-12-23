import 'package:material_ui/material_ui.dart';

enum ScriptMode {
  printScript, // דְּפוּס
  cursiveScript, // כְּתָב
}

extension ScriptModeX on ScriptMode {
  String get fontFamily =>
      this == ScriptMode.printScript ? 'HebrewPrint' : 'HebrewCursive';

  String get labelNikud =>
      this == ScriptMode.printScript ? 'דְּפוּס' : 'כְּתָב';
}

class HighlightedWordParts {
  final String before;
  final String highlighted;
  final String after;

  const HighlightedWordParts({
    required this.before,
    required this.highlighted,
    required this.after,
  });
}

class HebrewWord {
  final String id;
  final String textNikud;
  final String emoji;

  const HebrewWord({
    required this.id,
    required this.textNikud,
    required this.emoji,
  });

  String get audioAsset => 'audio/words/$id.mp3';

  /// Splits [textNikud] into grapheme clusters (base Hebrew letter + its combining
  /// Nikud / Dagesh / Shin-dot / Geresh marks) so highlighting the first or last
  /// letter preserves accurate Nikud positioning in HarfBuzz/Skia/Impeller.
  HighlightedWordParts splitForHighlight({required bool highlightLast}) {
    final clusters = _splitHebrewClusters(textNikud);
    if (clusters.isEmpty) {
      return HighlightedWordParts(
        before: '',
        highlighted: textNikud,
        after: '',
      );
    }
    if (!highlightLast) {
      return HighlightedWordParts(
        before: '',
        highlighted: clusters.first,
        after: clusters.skip(1).join(),
      );
    } else {
      return HighlightedWordParts(
        before: clusters.take(clusters.length - 1).join(),
        highlighted: clusters.last,
        after: '',
      );
    }
  }

  static bool _isCombiningOrGeresh(int rune) {
    // Hebrew combining marks U+0591..U+05C7, plus Hebrew Geresh U+05F3 and ASCII apostrophe
    return (rune >= 0x0591 && rune <= 0x05C7) ||
        rune == 0x05F3 ||
        rune == 0x0027;
  }

  static List<String> _splitHebrewClusters(String text) {
    final runes = text.runes.toList();
    final List<String> clusters = [];
    StringBuffer? current;

    for (final rune in runes) {
      if (_isCombiningOrGeresh(rune) && current != null) {
        current.writeCharCode(rune);
      } else {
        if (current != null) {
          clusters.add(current.toString());
        }
        current = StringBuffer()..writeCharCode(rune);
      }
    }
    if (current != null) {
      clusters.add(current.toString());
    }
    return clusters;
  }
}

class HebrewLetter {
  final int order;
  final String id;
  final String letter;
  final String nameNikud;
  final bool isFinal;
  final String? regularPair;
  final Color accentColor;
  final List<HebrewWord> words;

  const HebrewLetter({
    required this.order,
    required this.id,
    required this.letter,
    required this.nameNikud,
    required this.isFinal,
    this.regularPair,
    required this.accentColor,
    required this.words,
  });

  String get letterAudioAsset => 'audio/letters/$id.mp3';
  String get whereAudioAsset => 'audio/phrases/where_$id.mp3';
}

const List<Color> _kPalette = [
  Color(0xFFE53935), // Coral Red
  Color(0xFFFB8C00), // Tangerine
  Color(0xFFF6BF26), // Sunny Gold
  Color(0xFF43A047), // Leaf Green
  Color(0xFF00ACC1), // Aqua Cyan
  Color(0xFF1E88E5), // Sky Blue
  Color(0xFF5E35B1), // Royal Violet
  Color(0xFFD81B60), // Berry Pink
  Color(0xFF00897B), // Mint Teal
];

Color _colorAt(int idx) => _kPalette[idx % _kPalette.length];

final List<HebrewLetter> kHebrewLetters = [
  HebrewLetter(
    order: 1,
    id: '01_alef',
    letter: 'א',
    nameNikud: 'אָלֶף',
    isFinal: false,
    accentColor: _colorAt(0),
    words: const [
      HebrewWord(id: 'arye', textNikud: 'אַרְיֵה', emoji: '🦁'),
      HebrewWord(id: 'avatiach', textNikud: 'אֲבַטִּיחַ', emoji: '🍉'),
      HebrewWord(id: 'arnav', textNikud: 'אַרְנָב', emoji: '🐰'),
    ],
  ),
  HebrewLetter(
    order: 2,
    id: '02_bet',
    letter: 'ב',
    nameNikud: 'בֵּית',
    isFinal: false,
    accentColor: _colorAt(1),
    words: const [
      HebrewWord(id: 'balon', textNikud: 'בַּלּוֹן', emoji: '🎈'),
      HebrewWord(id: 'banana', textNikud: 'בָּנָנָה', emoji: '🍌'),
      HebrewWord(id: 'barvaz', textNikud: 'בַּרְוָז', emoji: '🦆'),
    ],
  ),
  HebrewLetter(
    order: 3,
    id: '03_gimel',
    letter: 'ג',
    nameNikud: 'גִּימֶל',
    isFinal: false,
    accentColor: _colorAt(2),
    words: const [
      HebrewWord(id: 'glida', textNikud: 'גְּלִידָה', emoji: '🍦'),
      HebrewWord(id: 'gezer', textNikud: 'גֶּזֶר', emoji: '🥕'),
      HebrewWord(id: 'gamal', textNikud: 'גָּמָל', emoji: '🐪'),
    ],
  ),
  HebrewLetter(
    order: 4,
    id: '04_dalet',
    letter: 'ד',
    nameNikud: 'דָּלֶת',
    isFinal: false,
    accentColor: _colorAt(3),
    words: const [
      HebrewWord(id: 'dag', textNikud: 'דָּג', emoji: '🐟'),
      HebrewWord(id: 'dvora', textNikud: 'דְּבוֹרָה', emoji: '🐝'),
      HebrewWord(id: 'dubon', textNikud: 'דּוּבּוֹן', emoji: '🧸'),
    ],
  ),
  HebrewLetter(
    order: 5,
    id: '05_he',
    letter: 'ה',
    nameNikud: 'הֵא',
    isFinal: false,
    accentColor: _colorAt(4),
    words: const [
      HebrewWord(id: 'har', textNikud: 'הַר', emoji: '⛰️'),
      HebrewWord(id: 'hipopotam', textNikud: 'הִיפּוֹפּוֹטָם', emoji: '🦛'),
      HebrewWord(id: 'haftaa', textNikud: 'הַפְתָּעָה', emoji: '🎁'),
    ],
  ),
  HebrewLetter(
    order: 6,
    id: '06_vav',
    letter: 'ו',
    nameNikud: 'וָו',
    isFinal: false,
    accentColor: _colorAt(5),
    words: const [
      HebrewWord(id: 'vered', textNikud: 'וֶרֶד', emoji: '🌹'),
      HebrewWord(id: 'vilon', textNikud: 'וִילוֹן', emoji: '🪟'),
      HebrewWord(id: 'vafel', textNikud: 'וָפֶל', emoji: '🧇'),
    ],
  ),
  HebrewLetter(
    order: 7,
    id: '07_zayin',
    letter: 'ז',
    nameNikud: 'זַיִן',
    isFinal: false,
    accentColor: _colorAt(6),
    words: const [
      HebrewWord(id: 'zebra', textNikud: 'זֶבְּרָה', emoji: '🦓'),
      HebrewWord(id: 'zachal', textNikud: 'זַחַל', emoji: '🐛'),
      HebrewWord(id: 'zer', textNikud: 'זֵר', emoji: '💐'),
    ],
  ),
  HebrewLetter(
    order: 8,
    id: '08_chet',
    letter: 'ח',
    nameNikud: 'חֵית',
    isFinal: false,
    accentColor: _colorAt(7),
    words: const [
      HebrewWord(id: 'chatul', textNikud: 'חָתוּל', emoji: '🐱'),
      HebrewWord(id: 'chilazon', textNikud: 'חִלָּזוֹן', emoji: '🐌'),
      HebrewWord(id: 'chalav', textNikud: 'חָלָב', emoji: '🥛'),
    ],
  ),
  HebrewLetter(
    order: 9,
    id: '09_tet',
    letter: 'ט',
    nameNikud: 'טֵית',
    isFinal: false,
    accentColor: _colorAt(8),
    words: const [
      HebrewWord(id: 'til', textNikud: 'טִיל', emoji: '🚀'),
      HebrewWord(id: 'traktor', textNikud: 'טְרַקְטוֹר', emoji: '🚜'),
      HebrewWord(id: 'tavas', textNikud: 'טַוָּס', emoji: '🦚'),
    ],
  ),
  HebrewLetter(
    order: 10,
    id: '10_yod',
    letter: 'י',
    nameNikud: 'יוֹד',
    isFinal: false,
    accentColor: _colorAt(0),
    words: const [
      HebrewWord(id: 'yareach', textNikud: 'יָרֵחַ', emoji: '🌙'),
      HebrewWord(id: 'yanshuf', textNikud: 'יַנְשׁוּף', emoji: '🦉'),
      HebrewWord(id: 'yam_yod', textNikud: 'יָם', emoji: '🌊'),
    ],
  ),
  HebrewLetter(
    order: 11,
    id: '11_kaf',
    letter: 'כ',
    nameNikud: 'כַּף',
    isFinal: false,
    accentColor: _colorAt(1),
    words: const [
      HebrewWord(id: 'kelev', textNikud: 'כֶּלֶב', emoji: '🐶'),
      HebrewWord(id: 'kadur', textNikud: 'כַּדּוּר', emoji: '⚽'),
      HebrewWord(id: 'kochav', textNikud: 'כּוֹכָב', emoji: '⭐'),
    ],
  ),
  HebrewLetter(
    order: 12,
    id: '12_lamed',
    letter: 'ל',
    nameNikud: 'לָמֶד',
    isFinal: false,
    accentColor: _colorAt(2),
    words: const [
      HebrewWord(id: 'lev', textNikud: 'לֵב', emoji: '❤️'),
      HebrewWord(id: 'limon', textNikud: 'לִימוֹן', emoji: '🍋'),
      HebrewWord(id: 'livyatan', textNikud: 'לִוְיָתָן', emoji: '🐋'),
    ],
  ),
  HebrewLetter(
    order: 13,
    id: '13_mem',
    letter: 'מ',
    nameNikud: 'מֵם',
    isFinal: false,
    accentColor: _colorAt(3),
    words: const [
      HebrewWord(id: 'matos', textNikud: 'מָטוֹס', emoji: '✈️'),
      HebrewWord(id: 'mechonit', textNikud: 'מְכוֹנִית', emoji: '🚗'),
      HebrewWord(id: 'mitriya', textNikud: 'מִטְרִיָּה', emoji: '☂️'),
    ],
  ),
  HebrewLetter(
    order: 14,
    id: '14_nun',
    letter: 'נ',
    nameNikud: 'נוּן',
    isFinal: false,
    accentColor: _colorAt(4),
    words: const [
      HebrewWord(id: 'namer', textNikud: 'נָמֵר', emoji: '🐯'),
      HebrewWord(id: 'nachash', textNikud: 'נָחָשׁ', emoji: '🐍'),
      HebrewWord(id: 'nemala', textNikud: 'נְמָלָה', emoji: '🐜'),
    ],
  ),
  HebrewLetter(
    order: 15,
    id: '15_samech',
    letter: 'ס',
    nameNikud: 'סָמֶךְ',
    isFinal: false,
    accentColor: _colorAt(5),
    words: const [
      HebrewWord(id: 'sus', textNikud: 'סוּס', emoji: '🐴'),
      HebrewWord(id: 'sira', textNikud: 'סִירָה', emoji: '⛵'),
      HebrewWord(id: 'sefer', textNikud: 'סֵפֶר', emoji: '📚'),
    ],
  ),
  HebrewLetter(
    order: 16,
    id: '16_ayin',
    letter: 'ע',
    nameNikud: 'עַיִן',
    isFinal: false,
    accentColor: _colorAt(6),
    words: const [
      HebrewWord(id: 'uga', textNikud: 'עוּגָה', emoji: '🎂'),
      HebrewWord(id: 'achbar', textNikud: 'עַכְבָּר', emoji: '🐭'),
      HebrewWord(id: 'iparon', textNikud: 'עִפָּרוֹן', emoji: '✏️'),
    ],
  ),
  HebrewLetter(
    order: 17,
    id: '17_pe',
    letter: 'פ',
    nameNikud: 'פֵּא',
    isFinal: false,
    accentColor: _colorAt(7),
    words: const [
      HebrewWord(id: 'pil', textNikud: 'פִּיל', emoji: '🐘'),
      HebrewWord(id: 'parpar', textNikud: 'פַּרְפַּר', emoji: '🦋'),
      HebrewWord(id: 'perach', textNikud: 'פֶּרַח', emoji: '🌸'),
    ],
  ),
  HebrewLetter(
    order: 18,
    id: '18_tsadi',
    letter: 'צ',
    nameNikud: 'צַדִּי',
    isFinal: false,
    accentColor: _colorAt(8),
    words: const [
      HebrewWord(id: 'tsav', textNikud: 'צָב', emoji: '🐢'),
      HebrewWord(id: 'tsipor', textNikud: 'צִפּוֹר', emoji: '🐦'),
      HebrewWord(id: 'tsfardea', textNikud: 'צְפַרְדֵּעַ', emoji: '🐸'),
    ],
  ),
  HebrewLetter(
    order: 19,
    id: '19_kof',
    letter: 'ק',
    nameNikud: 'קוֹף',
    isFinal: false,
    accentColor: _colorAt(0),
    words: const [
      HebrewWord(id: 'kof_monkey', textNikud: 'קוֹף', emoji: '🐒'),
      HebrewWord(id: 'keshet', textNikud: 'קֶשֶׁת', emoji: '🌈'),
      HebrewWord(id: 'kenguru', textNikud: 'קֶנְגּוּרוּ', emoji: '🦘'),
    ],
  ),
  HebrewLetter(
    order: 20,
    id: '20_resh',
    letter: 'ר',
    nameNikud: 'רֵישׁ',
    isFinal: false,
    accentColor: _colorAt(1),
    words: const [
      HebrewWord(id: 'rakevet', textNikud: 'רַכֶּבֶת', emoji: '🚂'),
      HebrewWord(id: 'ramzor', textNikud: 'רַמְזוֹר', emoji: '🚦'),
      HebrewWord(id: 'robot', textNikud: 'רוֹבּוֹט', emoji: '🤖'),
    ],
  ),
  HebrewLetter(
    order: 21,
    id: '21_shin',
    letter: 'ש',
    nameNikud: 'שִׁין',
    isFinal: false,
    accentColor: _colorAt(2),
    words: const [
      HebrewWord(id: 'shemesh', textNikud: 'שֶׁמֶשׁ', emoji: '☀️'),
      HebrewWord(id: 'shual', textNikud: 'שׁוּעָל', emoji: '🦊'),
      HebrewWord(id: 'shokolad', textNikud: 'שׁוֹקוֹלָד', emoji: '🍫'),
    ],
  ),
  HebrewLetter(
    order: 22,
    id: '22_tav',
    letter: 'ת',
    nameNikud: 'תָּו',
    isFinal: false,
    accentColor: _colorAt(3),
    words: const [
      HebrewWord(id: 'tapuach', textNikud: 'תַּפּוּחַ', emoji: '🍎'),
      HebrewWord(id: 'tut', textNikud: 'תּוּת', emoji: '🍓'),
      HebrewWord(id: 'tmanun', textNikud: 'תְּמָנוּן', emoji: '🐙'),
    ],
  ),
  // 5 Final Letters (אוֹתִיּוֹת סוֹפִיּוֹת)
  HebrewLetter(
    order: 23,
    id: '23_khaf_sofit',
    letter: 'ך',
    nameNikud: 'כַּף סוֹפִית',
    isFinal: true,
    regularPair: 'כ',
    accentColor: const Color(0xFF7B1FA2),
    words: const [
      HebrewWord(id: 'melech', textNikud: 'מֶלֶךְ', emoji: '👑'),
      HebrewWord(id: 'nasich', textNikud: 'נָסִיךְ', emoji: '🤴'),
      HebrewWord(id: 'chiyuch', textNikud: 'חִיּוּךְ', emoji: '😊'),
    ],
  ),
  HebrewLetter(
    order: 24,
    id: '24_mem_sofit',
    letter: 'ם',
    nameNikud: 'מֵם סוֹפִית',
    isFinal: true,
    regularPair: 'מ',
    accentColor: const Color(0xFF00838F),
    words: const [
      HebrewWord(id: 'shalom', textNikud: 'שָׁלוֹם', emoji: '👋'),
      HebrewWord(id: 'lechem', textNikud: 'לֶחֶם', emoji: '🍞'),
      HebrewWord(id: 'yahalom', textNikud: 'יַהֲלוֹם', emoji: '💎'),
    ],
  ),
  HebrewLetter(
    order: 25,
    id: '25_nun_sofit',
    letter: 'ן',
    nameNikud: 'נוּן סוֹפִית',
    isFinal: true,
    regularPair: 'נ',
    accentColor: const Color(0xFFEF6C00),
    words: const [
      HebrewWord(id: 'anan', textNikud: 'עָנָן', emoji: '☁️'),
      HebrewWord(id: 'paamon', textNikud: 'פַּעֲמוֹן', emoji: '🔔'),
      HebrewWord(id: 'pingvin', textNikud: 'פִּינְגְּוִין', emoji: '🐧'),
    ],
  ),
  HebrewLetter(
    order: 26,
    id: '26_pe_sofit',
    letter: 'ף',
    nameNikud: 'פֵּא סוֹפִית',
    isFinal: true,
    regularPair: 'פ',
    accentColor: const Color(0xFFC2185B),
    words: const [
      HebrewWord(id: 'tof', textNikud: 'תֹּף', emoji: '🥁'),
      HebrewWord(id: 'jiraf', textNikud: 'גִּ׳ירָף', emoji: '🦒'),
      HebrewWord(id: 'chof', textNikud: 'חוֹף', emoji: '🏖️'),
    ],
  ),
  HebrewLetter(
    order: 27,
    id: '27_tsadi_sofit',
    letter: 'ץ',
    nameNikud: 'צַדִּי סוֹפִית',
    isFinal: true,
    regularPair: 'צ',
    accentColor: const Color(0xFF2E7D32),
    words: const [
      HebrewWord(id: 'ets', textNikud: 'עֵץ', emoji: '🌳'),
      HebrewWord(id: 'mits', textNikud: 'מִיץ', emoji: '🧃'),
      HebrewWord(id: 'atsits', textNikud: 'עָצִיץ', emoji: '🪴'),
    ],
  ),
];
