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
  final String targetBaseChar;
  final bool preferRafeOrMiddle;

  const HebrewWord({
    required this.id,
    required this.textNikud,
    required this.emoji,
    required this.targetBaseChar,
    this.preferRafeOrMiddle = false,
  });

  String get audioAsset => 'audio/words/$id.mp3';

  /// Highlights the exact target Hebrew letter cluster (including all attached
  /// Nikud / Dagesh / Shin-Sin dots) inside [textNikud], whether at the start,
  /// middle (e.g. rafe ב/כ/פ or full cholam/shuruk ו), or end (final letters).
  HighlightedWordParts splitForHighlight({required bool highlightLast}) {
    final clusters = _splitHebrewClusters(textNikud);
    if (clusters.isEmpty) {
      return HighlightedWordParts(
        before: '',
        highlighted: textNikud,
        after: '',
      );
    }
    int targetIdx = -1;
    if (highlightLast) {
      for (int i = clusters.length - 1; i >= 0; i--) {
        if (clusters[i].startsWith(targetBaseChar)) {
          targetIdx = i;
          break;
        }
      }
      if (targetIdx < 0) targetIdx = clusters.length - 1;
    } else if (preferRafeOrMiddle) {
      // Find a matching base letter without dagesh (U+05BC), or last matching occurrence
      for (int i = 0; i < clusters.length; i++) {
        if (clusters[i].startsWith(targetBaseChar) && !clusters[i].contains('\u05BC')) {
          targetIdx = i;
          break;
        }
      }
      if (targetIdx < 0) {
        targetIdx = clusters.indexWhere((c) => c.startsWith(targetBaseChar));
      }
    } else {
      targetIdx = clusters.indexWhere((c) => c.startsWith(targetBaseChar));
    }
    if (targetIdx < 0) targetIdx = highlightLast ? clusters.length - 1 : 0;

    return HighlightedWordParts(
      before: clusters.take(targetIdx).join(),
      highlighted: clusters[targetIdx],
      after: clusters.skip(targetIdx + 1).join(),
    );
  }

  static bool _isCombiningOrGeresh(int rune) {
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
        if (current != null) clusters.add(current.toString());
        current = StringBuffer()..writeCharCode(rune);
      }
    }
    if (current != null) clusters.add(current.toString());
    return clusters;
  }
}

class NikudForm {
  final String id;
  final String symbol;
  final String nikudName;
  final String syllableAudioId;
  final List<HebrewWord> words;

  const NikudForm({
    required this.id,
    required this.symbol,
    required this.nikudName,
    required this.syllableAudioId,
    required this.words,
  });

  String get syllableAudioAsset => 'audio/syllables/$syllableAudioId.mp3';
}

class PronunciationVariant {
  final String id;
  final String label;
  final List<NikudForm> forms;

  const PronunciationVariant({
    required this.id,
    required this.label,
    required this.forms,
  });
}

class HebrewLetter {
  final int order;
  final String id;
  final String letter;
  final String nameNikud;
  final bool isFinal;
  final String? regularPair;
  final Color accentColor;
  final List<PronunciationVariant> variants;

  const HebrewLetter({
    required this.order,
    required this.id,
    required this.letter,
    required this.nameNikud,
    required this.isFinal,
    this.regularPair,
    required this.accentColor,
    required this.variants,
  });

  String get letterAudioAsset => 'audio/letters/$id.mp3';
  String get whereAudioAsset => 'audio/phrases/where_$id.mp3';

  /// Flattened list of all words across all pronunciation variants and Nikud forms.
  List<HebrewWord> get words => [
    for (final v in variants)
      for (final f in v.forms) ...f.words,
  ];
}

const List<Color> _kPalette = [
  Color(0xFFE53935),
  Color(0xFFFB8C00),
  Color(0xFFF6BF26),
  Color(0xFF43A047),
  Color(0xFF00ACC1),
  Color(0xFF1E88E5),
  Color(0xFF5E35B1),
  Color(0xFFD81B60),
  Color(0xFF00897B),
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
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'א',
        forms: [
          NikudForm(
            id: 'a',
            symbol: 'אָ / אַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '01_alef_main_a',
            words: [
              HebrewWord(id: 'arye', textNikud: 'אַרְיֵה', emoji: '🦁', targetBaseChar: 'א', preferRafeOrMiddle: false),
              HebrewWord(id: 'arnav', textNikud: 'אַרְנָב', emoji: '🐰', targetBaseChar: 'א', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'e',
            symbol: 'אֵ / אֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '01_alef_main_e',
            words: [
              HebrewWord(id: 'efroach', textNikud: 'אֶפְרוֹחַ', emoji: '🐥', targetBaseChar: 'א', preferRafeOrMiddle: false),
              HebrewWord(id: 'etsba', textNikud: 'אֶצְבַּע', emoji: '☝️', targetBaseChar: 'א', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'i',
            symbol: 'אִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '01_alef_main_i',
            words: [
              HebrewWord(id: 'ima', textNikud: 'אִמָּא', emoji: '👩', targetBaseChar: 'א', preferRafeOrMiddle: false),
              HebrewWord(id: 'iy', textNikud: 'אִי', emoji: '🏝️', targetBaseChar: 'א', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'o',
            symbol: 'אוֹ / אֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '01_alef_main_o',
            words: [
              HebrewWord(id: 'ofanayim', textNikud: 'אוֹפַנַּיִם', emoji: '🚲', targetBaseChar: 'א', preferRafeOrMiddle: false),
              HebrewWord(id: 'orez', textNikud: 'אֹרֶז', emoji: '🍚', targetBaseChar: 'א', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'u',
            symbol: 'אוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '01_alef_main_u',
            words: [
              HebrewWord(id: 'uchmaniyot', textNikud: 'אוּכְמָנִיּוֹת', emoji: '🫐', targetBaseChar: 'א', preferRafeOrMiddle: false),
              HebrewWord(id: 'ukaf', textNikud: 'אוּכָף', emoji: '🐎', targetBaseChar: 'א', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'chataf',
            symbol: 'אֲ / אֱ / אֳ',
            nikudName: 'חֲטָפִים',
            syllableAudioId: '01_alef_main_chataf',
            words: [
              HebrewWord(id: 'avatiach', textNikud: 'אֲבַטִּיחַ', emoji: '🍉', targetBaseChar: 'א', preferRafeOrMiddle: false),
              HebrewWord(id: 'egoz', textNikud: 'אֱגוֹז', emoji: '🌰', targetBaseChar: 'א', preferRafeOrMiddle: false),
              HebrewWord(id: 'oniya', textNikud: 'אֳנִיָּה', emoji: '🚢', targetBaseChar: 'א', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 2,
    id: '02_bet',
    letter: 'ב',
    nameNikud: 'בֵּית',
    isFinal: false,
    accentColor: _colorAt(1),
    variants: const [
      PronunciationVariant(
        id: 'dagesh',
        label: 'בּ דְּגוּשָׁה',
        forms: [
          NikudForm(
            id: 'ba',
            symbol: 'בָּ / בַּ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '02_bet_dagesh_ba',
            words: [
              HebrewWord(id: 'balon', textNikud: 'בַּלּוֹן', emoji: '🎈', targetBaseChar: 'ב', preferRafeOrMiddle: false),
              HebrewWord(id: 'banana', textNikud: 'בָּנָנָה', emoji: '🍌', targetBaseChar: 'ב', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'be',
            symbol: 'בֵּ / בֶּ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '02_bet_dagesh_be',
            words: [
              HebrewWord(id: 'beitsa', textNikud: 'בֵּיצָה', emoji: '🥚', targetBaseChar: 'ב', preferRafeOrMiddle: false),
              HebrewWord(id: 'beged', textNikud: 'בֶּגֶד', emoji: '👕', targetBaseChar: 'ב', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'bi',
            symbol: 'בִּ',
            nikudName: 'חִירִיק',
            syllableAudioId: '02_bet_dagesh_bi',
            words: [
              HebrewWord(id: 'binyan', textNikud: 'בִּנְיָן', emoji: '🏢', targetBaseChar: 'ב', preferRafeOrMiddle: false),
              HebrewWord(id: 'bimba', textNikud: 'בִּימְבָּה', emoji: '🛺', targetBaseChar: 'ב', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'bo',
            symbol: 'בֹּ / בּוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '02_bet_dagesh_bo',
            words: [
              HebrewWord(id: 'boker', textNikud: 'בֹּקֶר', emoji: '🌅', targetBaseChar: 'ב', preferRafeOrMiddle: false),
              HebrewWord(id: 'buot', textNikud: 'בּוֹעוֹת', emoji: '🫧', targetBaseChar: 'ב', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'bu',
            symbol: 'בֻּ / בּוּ',
            nikudName: 'קֻבּוּץ / שׁוּרוּק',
            syllableAudioId: '02_bet_dagesh_bu',
            words: [
              HebrewWord(id: 'buba', textNikud: 'בֻּבָּה', emoji: '🎎', targetBaseChar: 'ב', preferRafeOrMiddle: false),
              HebrewWord(id: 'bul', textNikud: 'בּוּל', emoji: '✉️', targetBaseChar: 'ב', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'b_shva',
            symbol: 'בְּ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '02_bet_dagesh_b_shva',
            words: [
              HebrewWord(id: 'brecha', textNikud: 'בְּרֵכָה', emoji: '🏊', targetBaseChar: 'ב', preferRafeOrMiddle: false),
              HebrewWord(id: 'brakim', textNikud: 'בְּרָקִים', emoji: '⚡', targetBaseChar: 'ב', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
      PronunciationVariant(
        id: 'rafe',
        label: 'ב רְפוּיָה',
        forms: [
          NikudForm(
            id: 'va',
            symbol: 'בָ / בַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '02_bet_rafe_va',
            words: [
              HebrewWord(id: 'lavan', textNikud: 'לָבָן', emoji: '🤍', targetBaseChar: 'ב', preferRafeOrMiddle: true),
              HebrewWord(id: 'ahava', textNikud: 'אַהֲבָה', emoji: '❤️', targetBaseChar: 'ב', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 've',
            symbol: 'בֵ / בֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '02_bet_rafe_ve',
            words: [
              HebrewWord(id: 'chaver', textNikud: 'חָבֵר', emoji: '👦', targetBaseChar: 'ב', preferRafeOrMiddle: true),
              HebrewWord(id: 'rakevet_v', textNikud: 'רַכֶּבֶת', emoji: '🚂', targetBaseChar: 'ב', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'vi',
            symbol: 'בִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '02_bet_rafe_vi',
            words: [
              HebrewWord(id: 'anavim', textNikud: 'עֲנָבִים', emoji: '🍇', targetBaseChar: 'ב', preferRafeOrMiddle: true),
              HebrewWord(id: 'aviv', textNikud: 'אָבִיב', emoji: '🌼', targetBaseChar: 'ב', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'vo',
            symbol: 'בוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '02_bet_rafe_vo',
            words: [
              HebrewWord(id: 'svivon_v', textNikud: 'סְבִיבוֹן', emoji: '🪀', targetBaseChar: 'ב', preferRafeOrMiddle: true),
              HebrewWord(id: 'dvora_v', textNikud: 'דְּבוֹרָה', emoji: '🐝', targetBaseChar: 'ב', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'vu',
            symbol: 'בוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '02_bet_rafe_vu',
            words: [
              HebrewWord(id: 'zvuv_v', textNikud: 'זְבוּב', emoji: '🪰', targetBaseChar: 'ב', preferRafeOrMiddle: true),
              HebrewWord(id: 'shavua', textNikud: 'שָׁבוּעַ', emoji: '📅', targetBaseChar: 'ב', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'v_shva',
            symbol: 'בְ / ב',
            nikudName: 'שְׁוָא / סוֹף',
            syllableAudioId: '02_bet_rafe_v_shva',
            words: [
              HebrewWord(id: 'mivreshet', textNikud: 'מִבְרֶשֶׁת', emoji: '🪥', targetBaseChar: 'ב', preferRafeOrMiddle: true),
              HebrewWord(id: 'kochav_v', textNikud: 'כּוֹכָב', emoji: '⭐', targetBaseChar: 'ב', preferRafeOrMiddle: true),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 3,
    id: '03_gimel',
    letter: 'ג',
    nameNikud: 'גִּימֶל',
    isFinal: false,
    accentColor: _colorAt(2),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ג',
        forms: [
          NikudForm(
            id: 'ga',
            symbol: 'גָּ / גַּ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '03_gimel_main_ga',
            words: [
              HebrewWord(id: 'gamal', textNikud: 'גָּמָל', emoji: '🐪', targetBaseChar: 'ג', preferRafeOrMiddle: false),
              HebrewWord(id: 'galgal', textNikud: 'גַּלְגַּל', emoji: '🛞', targetBaseChar: 'ג', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ge',
            symbol: 'גֵּ / גֶּ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '03_gimel_main_ge',
            words: [
              HebrewWord(id: 'gezer', textNikud: 'גֶּזֶר', emoji: '🥕', targetBaseChar: 'ג', preferRafeOrMiddle: false),
              HebrewWord(id: 'geshem', textNikud: 'גֶּשֶׁם', emoji: '🌧️', targetBaseChar: 'ג', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'gi',
            symbol: 'גִּ',
            nikudName: 'חִירִיק',
            syllableAudioId: '03_gimel_main_gi',
            words: [
              HebrewWord(id: 'gitara', textNikud: 'גִּיטָרָה', emoji: '🎸', targetBaseChar: 'ג', preferRafeOrMiddle: false),
              HebrewWord(id: 'gina', textNikud: 'גִּנָּה', emoji: '🏡', targetBaseChar: 'ג', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'go',
            symbol: 'גּוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '03_gimel_main_go',
            words: [
              HebrewWord(id: 'gorila', textNikud: 'גּוֹרִילָה', emoji: '🦍', targetBaseChar: 'ג', preferRafeOrMiddle: false),
              HebrewWord(id: 'gozal', textNikud: 'גּוֹזָל', emoji: '🐣', targetBaseChar: 'ג', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'gu',
            symbol: 'גּוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '03_gimel_main_gu',
            words: [
              HebrewWord(id: 'gur', textNikud: 'גּוּר', emoji: '🐶', targetBaseChar: 'ג', preferRafeOrMiddle: false),
              HebrewWord(id: 'gula', textNikud: 'גּוּלָה', emoji: '🔮', targetBaseChar: 'ג', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'g_shva',
            symbol: 'גְּ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '03_gimel_main_g_shva',
            words: [
              HebrewWord(id: 'glida', textNikud: 'גְּלִידָה', emoji: '🍦', targetBaseChar: 'ג', preferRafeOrMiddle: false),
              HebrewWord(id: 'gvina', textNikud: 'גְּבִינָה', emoji: '🧀', targetBaseChar: 'ג', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 4,
    id: '04_dalet',
    letter: 'ד',
    nameNikud: 'דָּלֶת',
    isFinal: false,
    accentColor: _colorAt(3),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ד',
        forms: [
          NikudForm(
            id: 'da',
            symbol: 'דָּ / דַּ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '04_dalet_main_da',
            words: [
              HebrewWord(id: 'dag', textNikud: 'דָּג', emoji: '🐟', targetBaseChar: 'ד', preferRafeOrMiddle: false),
              HebrewWord(id: 'dalaat', textNikud: 'דַּלַּעַת', emoji: '🎃', targetBaseChar: 'ד', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'de',
            symbol: 'דֵּ / דֶּ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '04_dalet_main_de',
            words: [
              HebrewWord(id: 'delet', textNikud: 'דֶּלֶת', emoji: '🚪', targetBaseChar: 'ד', preferRafeOrMiddle: false),
              HebrewWord(id: 'degel', textNikud: 'דֶּגֶל', emoji: '🏳️', targetBaseChar: 'ד', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'di',
            symbol: 'דִּ',
            nikudName: 'חִירִיק',
            syllableAudioId: '04_dalet_main_di',
            words: [
              HebrewWord(id: 'dinozaur', textNikud: 'דִּינוֹזָאוּר', emoji: '🦕', targetBaseChar: 'ד', preferRafeOrMiddle: false),
              HebrewWord(id: 'dira', textNikud: 'דִּירָה', emoji: '🏠', targetBaseChar: 'ד', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'do',
            symbol: 'דֹּ / דּוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '04_dalet_main_do',
            words: [
              HebrewWord(id: 'dov', textNikud: 'דֹּב', emoji: '🐻', targetBaseChar: 'ד', preferRafeOrMiddle: false),
              HebrewWord(id: 'dolfin', textNikud: 'דּוֹלְפִין', emoji: '🐬', targetBaseChar: 'ד', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'du',
            symbol: 'דֻּ / דּוּ',
            nikudName: 'קֻבּוּץ / שׁוּרוּק',
            syllableAudioId: '04_dalet_main_du',
            words: [
              HebrewWord(id: 'dubon', textNikud: 'דֻּבּוֹן', emoji: '🧸', targetBaseChar: 'ד', preferRafeOrMiddle: false),
              HebrewWord(id: 'duvdevan', textNikud: 'דֻּבְדְּבָן', emoji: '🍒', targetBaseChar: 'ד', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'd_shva',
            symbol: 'דְּ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '04_dalet_main_d_shva',
            words: [
              HebrewWord(id: 'dvora', textNikud: 'דְּבוֹרָה', emoji: '🐝', targetBaseChar: 'ד', preferRafeOrMiddle: false),
              HebrewWord(id: 'dli', textNikud: 'דְּלִי', emoji: '🪣', targetBaseChar: 'ד', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 5,
    id: '05_he',
    letter: 'ה',
    nameNikud: 'הֵא',
    isFinal: false,
    accentColor: _colorAt(4),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ה',
        forms: [
          NikudForm(
            id: 'ha',
            symbol: 'הָ / הַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '05_he_main_ha',
            words: [
              HebrewWord(id: 'har', textNikud: 'הַר', emoji: '⛰️', targetBaseChar: 'ה', preferRafeOrMiddle: false),
              HebrewWord(id: 'haftaa', textNikud: 'הַפְתָּעָה', emoji: '🎁', targetBaseChar: 'ה', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'he',
            symbol: 'הֵ / הֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '05_he_main_he',
            words: [
              HebrewWord(id: 'hege', textNikud: 'הֶגֶה', emoji: '🛞', targetBaseChar: 'ה', preferRafeOrMiddle: false),
              HebrewWord(id: 'hed', textNikud: 'הֵד', emoji: '🗣️', targetBaseChar: 'ה', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'hi',
            symbol: 'הִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '05_he_main_hi',
            words: [
              HebrewWord(id: 'hipopotam', textNikud: 'הִיפּוֹפּוֹטָם', emoji: '🦛', targetBaseChar: 'ה', preferRafeOrMiddle: false),
              HebrewWord(id: 'hine', textNikud: 'הִנֵּה', emoji: '👀', targetBaseChar: 'ה', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ho',
            symbol: 'הוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '05_he_main_ho',
            words: [
              HebrewWord(id: 'horim', textNikud: 'הוֹרִים', emoji: '👨‍👩‍👦', targetBaseChar: 'ה', preferRafeOrMiddle: false),
              HebrewWord(id: 'hodaa', textNikud: 'הוֹדָעָה', emoji: '✉️', targetBaseChar: 'ה', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'hu',
            symbol: 'הוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '05_he_main_hu',
            words: [
              HebrewWord(id: 'hulahup', textNikud: 'הוּלָה־הוּפּ', emoji: '⭕', targetBaseChar: 'ה', preferRafeOrMiddle: false),
              HebrewWord(id: 'hu_word', textNikud: 'הוּא', emoji: '👉', targetBaseChar: 'ה', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ha_chataf',
            symbol: 'הֲ',
            nikudName: 'חֲטַף־פַּתַח',
            syllableAudioId: '05_he_main_ha_chataf',
            words: [
              HebrewWord(id: 'halichon', textNikud: 'הֲלִיכוֹן', emoji: '🏃', targetBaseChar: 'ה', preferRafeOrMiddle: false),
              HebrewWord(id: 'hagana', textNikud: 'הֲגָנָה', emoji: '🛡️', targetBaseChar: 'ה', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 6,
    id: '06_vav',
    letter: 'ו',
    nameNikud: 'וָו',
    isFinal: false,
    accentColor: _colorAt(5),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ו',
        forms: [
          NikudForm(
            id: 'va',
            symbol: 'וָ / וַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '06_vav_main_va',
            words: [
              HebrewWord(id: 'varod', textNikud: 'וָרֹד', emoji: '🩷', targetBaseChar: 'ו', preferRafeOrMiddle: false),
              HebrewWord(id: 'vafel', textNikud: 'וַפֶל', emoji: '🧇', targetBaseChar: 'ו', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 've',
            symbol: 'וֵ / וֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '06_vav_main_ve',
            words: [
              HebrewWord(id: 'vered', textNikud: 'וֶרֶד', emoji: '🌹', targetBaseChar: 'ו', preferRafeOrMiddle: false),
              HebrewWord(id: 'vest', textNikud: 'וֵסְט', emoji: '🦺', targetBaseChar: 'ו', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'vi',
            symbol: 'וִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '06_vav_main_vi',
            words: [
              HebrewWord(id: 'vilon', textNikud: 'וִילוֹן', emoji: '🪟', targetBaseChar: 'ו', preferRafeOrMiddle: false),
              HebrewWord(id: 'vitamin', textNikud: 'וִיטָמִין', emoji: '🍊', targetBaseChar: 'ו', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'vo_cholam',
            symbol: 'וֹ',
            nikudName: 'חוֹלָם מָלֵא',
            syllableAudioId: '06_vav_main_vo_cholam',
            words: [
              HebrewWord(id: 'balon_o', textNikud: 'בַּלּוֹן', emoji: '🎈', targetBaseChar: 'ו', preferRafeOrMiddle: true),
              HebrewWord(id: 'efroach_o', textNikud: 'אֶפְרוֹחַ', emoji: '🐥', targetBaseChar: 'ו', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'vu_shuruk',
            symbol: 'וּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '06_vav_main_vu_shuruk',
            words: [
              HebrewWord(id: 'tut_u', textNikud: 'תּוּת', emoji: '🍓', targetBaseChar: 'ו', preferRafeOrMiddle: true),
              HebrewWord(id: 'sus_u', textNikud: 'סוּס', emoji: '🐴', targetBaseChar: 'ו', preferRafeOrMiddle: true),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 7,
    id: '07_zayin',
    letter: 'ז',
    nameNikud: 'זַיִן',
    isFinal: false,
    accentColor: _colorAt(6),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ז',
        forms: [
          NikudForm(
            id: 'za',
            symbol: 'זָ / זַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '07_zayin_main_za',
            words: [
              HebrewWord(id: 'zachal', textNikud: 'זַחַל', emoji: '🐛', targetBaseChar: 'ז', preferRafeOrMiddle: false),
              HebrewWord(id: 'zayit', textNikud: 'זַיִת', emoji: '🫒', targetBaseChar: 'ז', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ze',
            symbol: 'זֵ / זֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '07_zayin_main_ze',
            words: [
              HebrewWord(id: 'zebra', textNikud: 'זֶבְּרָה', emoji: '🦓', targetBaseChar: 'ז', preferRafeOrMiddle: false),
              HebrewWord(id: 'zer', textNikud: 'זֵר', emoji: '💐', targetBaseChar: 'ז', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'zi',
            symbol: 'זִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '07_zayin_main_zi',
            words: [
              HebrewWord(id: 'zikit', textNikud: 'זִיקִית', emoji: '🦎', targetBaseChar: 'ז', preferRafeOrMiddle: false),
              HebrewWord(id: 'zikukim', textNikud: 'זִיקוּקִים', emoji: '🎆', targetBaseChar: 'ז', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'zo',
            symbol: 'זֹ / זוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '07_zayin_main_zo',
            words: [
              HebrewWord(id: 'zohar', textNikud: 'זֹהַר', emoji: '✨', targetBaseChar: 'ז', preferRafeOrMiddle: false),
              HebrewWord(id: 'zochel', textNikud: 'זוֹחֵל', emoji: '🐛', targetBaseChar: 'ז', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'zu',
            symbol: 'זוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '07_zayin_main_zu',
            words: [
              HebrewWord(id: 'zug', textNikud: 'זוּג', emoji: '👟', targetBaseChar: 'ז', preferRafeOrMiddle: false),
              HebrewWord(id: 'zukini', textNikud: 'זוּכִּינִי', emoji: '🥒', targetBaseChar: 'ז', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'z_shva',
            symbol: 'זְ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '07_zayin_main_z_shva',
            words: [
              HebrewWord(id: 'zvuv', textNikud: 'זְבוּב', emoji: '🪰', targetBaseChar: 'ז', preferRafeOrMiddle: false),
              HebrewWord(id: 'zeev', textNikud: 'זְאֵב', emoji: '🐺', targetBaseChar: 'ז', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 8,
    id: '08_chet',
    letter: 'ח',
    nameNikud: 'חֵית',
    isFinal: false,
    accentColor: _colorAt(7),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ח',
        forms: [
          NikudForm(
            id: 'cha',
            symbol: 'חָ / חַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '08_chet_main_cha',
            words: [
              HebrewWord(id: 'chatul', textNikud: 'חָתוּל', emoji: '🐱', targetBaseChar: 'ח', preferRafeOrMiddle: false),
              HebrewWord(id: 'chalav', textNikud: 'חָלָב', emoji: '🥛', targetBaseChar: 'ח', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'che',
            symbol: 'חֵ / חֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '08_chet_main_che',
            words: [
              HebrewWord(id: 'cheder', textNikud: 'חֶדֶר', emoji: '🛏️', targetBaseChar: 'ח', preferRafeOrMiddle: false),
              HebrewWord(id: 'chets', textNikud: 'חֵץ', emoji: '🎯', targetBaseChar: 'ח', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'chi',
            symbol: 'חִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '08_chet_main_chi',
            words: [
              HebrewWord(id: 'chilazon', textNikud: 'חִלָּזוֹן', emoji: '🐌', targetBaseChar: 'ח', preferRafeOrMiddle: false),
              HebrewWord(id: 'chipushit', textNikud: 'חִפּוּשִׁית', emoji: '🐞', targetBaseChar: 'ח', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'cho',
            symbol: 'חֹ / חוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '08_chet_main_cho',
            words: [
              HebrewWord(id: 'chof_chet', textNikud: 'חוֹף', emoji: '🏖️', targetBaseChar: 'ח', preferRafeOrMiddle: false),
              HebrewWord(id: 'choref', textNikud: 'חֹרֶף', emoji: '⛄', targetBaseChar: 'ח', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'chu',
            symbol: 'חֻ / חוּ',
            nikudName: 'קֻבּוּץ / שׁוּרוּק',
            syllableAudioId: '08_chet_main_chu',
            words: [
              HebrewWord(id: 'chum', textNikud: 'חוּם', emoji: '🐻', targetBaseChar: 'ח', preferRafeOrMiddle: false),
              HebrewWord(id: 'chultsa', textNikud: 'חֻלְצָה', emoji: '👚', targetBaseChar: 'ח', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'cha_chataf',
            symbol: 'חֲ',
            nikudName: 'חֲטַף־פַּתַח',
            syllableAudioId: '08_chet_main_cha_chataf',
            words: [
              HebrewWord(id: 'chamor', textNikud: 'חֲמוֹר', emoji: '🫏', targetBaseChar: 'ח', preferRafeOrMiddle: false),
              HebrewWord(id: 'chalalit', textNikud: 'חֲלָלִית', emoji: '🚀', targetBaseChar: 'ח', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 9,
    id: '09_tet',
    letter: 'ט',
    nameNikud: 'טֵית',
    isFinal: false,
    accentColor: _colorAt(8),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ט',
        forms: [
          NikudForm(
            id: 'ta',
            symbol: 'טָ / טַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '09_tet_main_ta',
            words: [
              HebrewWord(id: 'tavas', textNikud: 'טַוָּס', emoji: '🦚', targetBaseChar: 'ט', preferRafeOrMiddle: false),
              HebrewWord(id: 'tabaat', textNikud: 'טַבַּעַת', emoji: '💍', targetBaseChar: 'ט', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'te',
            symbol: 'טֵ / טֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '09_tet_main_te',
            words: [
              HebrewWord(id: 'telefon', textNikud: 'טֶלֶפוֹן', emoji: '📞', targetBaseChar: 'ט', preferRafeOrMiddle: false),
              HebrewWord(id: 'teva', textNikud: 'טֶבַע', emoji: '🌿', targetBaseChar: 'ט', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ti',
            symbol: 'טִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '09_tet_main_ti',
            words: [
              HebrewWord(id: 'til', textNikud: 'טִיל', emoji: '🚀', targetBaseChar: 'ט', preferRafeOrMiddle: false),
              HebrewWord(id: 'tipa', textNikud: 'טִפָּה', emoji: '💧', targetBaseChar: 'ט', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'to',
            symbol: 'טוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '09_tet_main_to',
            words: [
              HebrewWord(id: 'tost', textNikud: 'טוֹסְט', emoji: '🥪', targetBaseChar: 'ט', preferRafeOrMiddle: false),
              HebrewWord(id: 'tov', textNikud: 'טוֹב', emoji: '👍', targetBaseChar: 'ט', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'tu',
            symbol: 'טוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '09_tet_main_tu',
            words: [
              HebrewWord(id: 'tustus', textNikud: 'טוּסְטוּס', emoji: '🛵', targetBaseChar: 'ט', preferRafeOrMiddle: false),
              HebrewWord(id: 'tukan', textNikud: 'טוּקָן', emoji: '🦜', targetBaseChar: 'ט', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 't_shva',
            symbol: 'טְ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '09_tet_main_t_shva',
            words: [
              HebrewWord(id: 'traktor', textNikud: 'טְרַקְטוֹר', emoji: '🚜', targetBaseChar: 'ט', preferRafeOrMiddle: false),
              HebrewWord(id: 'trampolina', textNikud: 'טְרַמְפּוֹלִינָה', emoji: '🤸', targetBaseChar: 'ט', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 10,
    id: '10_yod',
    letter: 'י',
    nameNikud: 'יוֹד',
    isFinal: false,
    accentColor: _colorAt(9),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'י',
        forms: [
          NikudForm(
            id: 'ya',
            symbol: 'יָ / יַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '10_yod_main_ya',
            words: [
              HebrewWord(id: 'yareach', textNikud: 'יָרֵחַ', emoji: '🌙', targetBaseChar: 'י', preferRafeOrMiddle: false),
              HebrewWord(id: 'yanshuf', textNikud: 'יַנְשׁוּף', emoji: '🦉', targetBaseChar: 'י', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ye',
            symbol: 'יֵ / יֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '10_yod_main_ye',
            words: [
              HebrewWord(id: 'yeled', textNikud: 'יֶלֶד', emoji: '👦', targetBaseChar: 'י', preferRafeOrMiddle: false),
              HebrewWord(id: 'yesh', textNikud: 'יֵשׁ', emoji: '🙌', targetBaseChar: 'י', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'yi',
            symbol: 'יִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '10_yod_main_yi',
            words: [
              HebrewWord(id: 'yisrael', textNikud: 'יִשְׂרָאֵל', emoji: '🇮🇱', targetBaseChar: 'י', preferRafeOrMiddle: false),
              HebrewWord(id: 'yishuv', textNikud: 'יִשּׁוּב', emoji: '🏘️', targetBaseChar: 'י', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'yo',
            symbol: 'יוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '10_yod_main_yo',
            words: [
              HebrewWord(id: 'yona', textNikud: 'יוֹנָה', emoji: '🕊️', targetBaseChar: 'י', preferRafeOrMiddle: false),
              HebrewWord(id: 'yom', textNikud: 'יוֹם', emoji: '☀️', targetBaseChar: 'י', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'yu',
            symbol: 'יוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '10_yod_main_yu',
            words: [
              HebrewWord(id: 'yuval', textNikud: 'יוּבַל', emoji: '🏞️', targetBaseChar: 'י', preferRafeOrMiddle: false),
              HebrewWord(id: 'yunikorn', textNikud: 'יוּנִיקוֹרְן', emoji: '🦄', targetBaseChar: 'י', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'y_shva',
            symbol: 'יְ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '10_yod_main_y_shva',
            words: [
              HebrewWord(id: 'yeladim', textNikud: 'יְלָדִים', emoji: '👧', targetBaseChar: 'י', preferRafeOrMiddle: false),
              HebrewWord(id: 'yerushalayim', textNikud: 'יְרוּשָׁלַיִם', emoji: '🕍', targetBaseChar: 'י', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 11,
    id: '11_kaf',
    letter: 'כ',
    nameNikud: 'כַּף',
    isFinal: false,
    accentColor: _colorAt(10),
    variants: const [
      PronunciationVariant(
        id: 'dagesh',
        label: 'כּ דְּגוּשָׁה',
        forms: [
          NikudForm(
            id: 'ka',
            symbol: 'כָּ / כַּ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '11_kaf_dagesh_ka',
            words: [
              HebrewWord(id: 'kadur', textNikud: 'כַּדּוּר', emoji: '⚽', targetBaseChar: 'כ', preferRafeOrMiddle: false),
              HebrewWord(id: 'kapit', textNikud: 'כַּפִּית', emoji: '🥄', targetBaseChar: 'כ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ke',
            symbol: 'כֵּ / כֶּ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '11_kaf_dagesh_ke',
            words: [
              HebrewWord(id: 'kelev', textNikud: 'כֶּלֶב', emoji: '🐶', targetBaseChar: 'כ', preferRafeOrMiddle: false),
              HebrewWord(id: 'keter', textNikud: 'כֶּתֶר', emoji: '👑', targetBaseChar: 'כ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ki',
            symbol: 'כִּ',
            nikudName: 'חִירִיק',
            syllableAudioId: '11_kaf_dagesh_ki',
            words: [
              HebrewWord(id: 'kise', textNikud: 'כִּסֵּא', emoji: '🪑', targetBaseChar: 'כ', preferRafeOrMiddle: false),
              HebrewWord(id: 'kinor', textNikud: 'כִּנּוֹר', emoji: '🎻', targetBaseChar: 'כ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ko',
            symbol: 'כֹּ / כּוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '11_kaf_dagesh_ko',
            words: [
              HebrewWord(id: 'kochav', textNikud: 'כּוֹכָב', emoji: '⭐', targetBaseChar: 'כ', preferRafeOrMiddle: false),
              HebrewWord(id: 'kova', textNikud: 'כּוֹבַע', emoji: '🧢', targetBaseChar: 'כ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ku',
            symbol: 'כֻּ / כּוּ',
            nikudName: 'קֻבּוּץ / שׁוּרוּק',
            syllableAudioId: '11_kaf_dagesh_ku',
            words: [
              HebrewWord(id: 'kulam', textNikud: 'כֻּלָּם', emoji: '👨‍👩‍👧‍👦', targetBaseChar: 'כ', preferRafeOrMiddle: false),
              HebrewWord(id: 'kuskus', textNikud: 'כּוּסְכּוּס', emoji: '🍲', targetBaseChar: 'כ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'k_shva',
            symbol: 'כְּ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '11_kaf_dagesh_k_shva',
            words: [
              HebrewWord(id: 'kfafa', textNikud: 'כְּפָפָה', emoji: '🧤', targetBaseChar: 'כ', preferRafeOrMiddle: false),
              HebrewWord(id: 'kvish', textNikud: 'כְּבִישׁ', emoji: '🛣️', targetBaseChar: 'כ', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
      PronunciationVariant(
        id: 'rafe',
        label: 'כ רְפוּיָה',
        forms: [
          NikudForm(
            id: 'kha',
            symbol: 'כָ / כַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '11_kaf_rafe_kha',
            words: [
              HebrewWord(id: 'bracha', textNikud: 'בְּרָכָה', emoji: '🙌', targetBaseChar: 'כ', preferRafeOrMiddle: true),
              HebrewWord(id: 'masecha', textNikud: 'מַסֵּכָה', emoji: '🎭', targetBaseChar: 'כ', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'khe',
            symbol: 'כֵ / כֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '11_kaf_rafe_khe',
            words: [
              HebrewWord(id: 'ochel_kh', textNikud: 'אוֹכֵל', emoji: '🍽️', targetBaseChar: 'כ', preferRafeOrMiddle: true),
              HebrewWord(id: 'shachen', textNikud: 'שָׁכֵן', emoji: '🏡', targetBaseChar: 'כ', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'khi',
            symbol: 'כִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '11_kaf_rafe_khi',
            words: [
              HebrewWord(id: 'malachim', textNikud: 'מַלְאָכִים', emoji: '👼', targetBaseChar: 'כ', preferRafeOrMiddle: true),
              HebrewWord(id: 'drachim', textNikud: 'דְּרָכִים', emoji: '🛤️', targetBaseChar: 'כ', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'kho',
            symbol: 'כוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '11_kaf_rafe_kho',
            words: [
              HebrewWord(id: 'mechonit_kh', textNikud: 'מְכוֹנִית', emoji: '🚗', targetBaseChar: 'כ', preferRafeOrMiddle: true),
              HebrewWord(id: 'nachon', textNikud: 'נָכוֹן', emoji: '✅', targetBaseChar: 'כ', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'khu',
            symbol: 'כוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '11_kaf_rafe_khu',
            words: [
              HebrewWord(id: 'zchuchit', textNikud: 'זְכוּכִית', emoji: '🔍', targetBaseChar: 'כ', preferRafeOrMiddle: true),
              HebrewWord(id: 'malchut', textNikud: 'מַלְכוּת', emoji: '👑', targetBaseChar: 'כ', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'kh_shva',
            symbol: 'כְ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '11_kaf_rafe_kh_shva',
            words: [
              HebrewWord(id: 'michnasayim', textNikud: 'מִכְנָסַיִם', emoji: '👖', targetBaseChar: 'כ', preferRafeOrMiddle: true),
              HebrewWord(id: 'michtav', textNikud: 'מִכְתָּב', emoji: '✉️', targetBaseChar: 'כ', preferRafeOrMiddle: true),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 12,
    id: '12_lamed',
    letter: 'ל',
    nameNikud: 'לָמֶד',
    isFinal: false,
    accentColor: _colorAt(11),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ל',
        forms: [
          NikudForm(
            id: 'la',
            symbol: 'לָ / לַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '12_lamed_main_la',
            words: [
              HebrewWord(id: 'lachmaniya', textNikud: 'לַחְמָנִיָּה', emoji: '🥖', targetBaseChar: 'ל', preferRafeOrMiddle: false),
              HebrewWord(id: 'layla', textNikud: 'לַיְלָה', emoji: '🌌', targetBaseChar: 'ל', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'le',
            symbol: 'לֵ / לֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '12_lamed_main_le',
            words: [
              HebrewWord(id: 'lev', textNikud: 'לֵב', emoji: '❤️', targetBaseChar: 'ל', preferRafeOrMiddle: false),
              HebrewWord(id: 'lechem_l', textNikud: 'לֶחֶם', emoji: '🍞', targetBaseChar: 'ל', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'li',
            symbol: 'לִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '12_lamed_main_li',
            words: [
              HebrewWord(id: 'limon', textNikud: 'לִימוֹן', emoji: '🍋', targetBaseChar: 'ל', preferRafeOrMiddle: false),
              HebrewWord(id: 'livyatan', textNikud: 'לִוְיָתָן', emoji: '🐋', targetBaseChar: 'ל', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'lo',
            symbol: 'לֹ / לוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '12_lamed_main_lo',
            words: [
              HebrewWord(id: 'loto', textNikud: 'לוֹטוֹ', emoji: '🎲', targetBaseChar: 'ל', preferRafeOrMiddle: false),
              HebrewWord(id: 'lo_word', textNikud: 'לֹא', emoji: '🙅', targetBaseChar: 'ל', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'lu',
            symbol: 'לוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '12_lamed_main_lu',
            words: [
              HebrewWord(id: 'luach', textNikud: 'לוּחַ', emoji: '📋', targetBaseChar: 'ל', preferRafeOrMiddle: false),
              HebrewWord(id: 'lul', textNikud: 'לוּל', emoji: '🐣', targetBaseChar: 'ל', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'l_shva',
            symbol: 'לְ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '12_lamed_main_l_shva',
            words: [
              HebrewWord(id: 'levena', textNikud: 'לְבֵנָה', emoji: '🧱', targetBaseChar: 'ל', preferRafeOrMiddle: false),
              HebrewWord(id: 'letaa', textNikud: 'לְטָאָה', emoji: '🦎', targetBaseChar: 'ל', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 13,
    id: '13_mem',
    letter: 'מ',
    nameNikud: 'מֵם',
    isFinal: false,
    accentColor: _colorAt(12),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'מ',
        forms: [
          NikudForm(
            id: 'ma',
            symbol: 'מָ / מַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '13_mem_main_ma',
            words: [
              HebrewWord(id: 'matos', textNikud: 'מָטוֹס', emoji: '✈️', targetBaseChar: 'מ', preferRafeOrMiddle: false),
              HebrewWord(id: 'mafteach', textNikud: 'מַפְתֵּחַ', emoji: '🔑', targetBaseChar: 'מ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'me',
            symbol: 'מֵ / מֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '13_mem_main_me',
            words: [
              HebrewWord(id: 'melech_m', textNikud: 'מֶלֶךְ', emoji: '👑', targetBaseChar: 'מ', preferRafeOrMiddle: false),
              HebrewWord(id: 'mea', textNikud: 'מֵאָה', emoji: '💯', targetBaseChar: 'מ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'mi',
            symbol: 'מִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '13_mem_main_mi',
            words: [
              HebrewWord(id: 'mitriya', textNikud: 'מִטְרִיָּה', emoji: '☂️', targetBaseChar: 'מ', preferRafeOrMiddle: false),
              HebrewWord(id: 'mits_m', textNikud: 'מִיץ', emoji: '🧃', targetBaseChar: 'מ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'mo',
            symbol: 'מוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '13_mem_main_mo',
            words: [
              HebrewWord(id: 'monit', textNikud: 'מוֹנִית', emoji: '🚕', targetBaseChar: 'מ', preferRafeOrMiddle: false),
              HebrewWord(id: 'mora', textNikud: 'מוֹרָה', emoji: '👩‍🏫', targetBaseChar: 'מ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'mu',
            symbol: 'מֻ / מוּ',
            nikudName: 'קֻבּוּץ / שׁוּרוּק',
            syllableAudioId: '13_mem_main_mu',
            words: [
              HebrewWord(id: 'muzika', textNikud: 'מוּזִיקָה', emoji: '🎵', targetBaseChar: 'מ', preferRafeOrMiddle: false),
              HebrewWord(id: 'musach', textNikud: 'מוּסָךְ', emoji: '🔧', targetBaseChar: 'מ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'm_shva',
            symbol: 'מְ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '13_mem_main_m_shva',
            words: [
              HebrewWord(id: 'mechonit', textNikud: 'מְכוֹנִית', emoji: '🚗', targetBaseChar: 'מ', preferRafeOrMiddle: false),
              HebrewWord(id: 'melafefon', textNikud: 'מְלָפְפוֹן', emoji: '🥒', targetBaseChar: 'מ', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 14,
    id: '14_nun',
    letter: 'נ',
    nameNikud: 'נוּן',
    isFinal: false,
    accentColor: _colorAt(13),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'נ',
        forms: [
          NikudForm(
            id: 'na',
            symbol: 'נָ / נַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '14_nun_main_na',
            words: [
              HebrewWord(id: 'namer', textNikud: 'נָמֵר', emoji: '🐯', targetBaseChar: 'נ', preferRafeOrMiddle: false),
              HebrewWord(id: 'nachash', textNikud: 'נָחָשׁ', emoji: '🐍', targetBaseChar: 'נ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ne',
            symbol: 'נֵ / נֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '14_nun_main_ne',
            words: [
              HebrewWord(id: 'ner', textNikud: 'נֵר', emoji: '🕯️', targetBaseChar: 'נ', preferRafeOrMiddle: false),
              HebrewWord(id: 'nesher', textNikud: 'נֶשֶׁר', emoji: '🦅', targetBaseChar: 'נ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ni',
            symbol: 'נִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '14_nun_main_ni',
            words: [
              HebrewWord(id: 'nitsan', textNikud: 'נִצָּן', emoji: '🌷', targetBaseChar: 'נ', preferRafeOrMiddle: false),
              HebrewWord(id: 'nigun_n', textNikud: 'נִגּוּן', emoji: '🎶', targetBaseChar: 'נ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'no',
            symbol: 'נוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '14_nun_main_no',
            words: [
              HebrewWord(id: 'notsa', textNikud: 'נוֹצָה', emoji: '🪶', targetBaseChar: 'נ', preferRafeOrMiddle: false),
              HebrewWord(id: 'nof', textNikud: 'נוֹף', emoji: '🏞️', targetBaseChar: 'נ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'nu',
            symbol: 'נוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '14_nun_main_nu',
            words: [
              HebrewWord(id: 'nura', textNikud: 'נוּרָה', emoji: '💡', targetBaseChar: 'נ', preferRafeOrMiddle: false),
              HebrewWord(id: 'nudels', textNikud: 'נוּדֶלְס', emoji: '🍜', targetBaseChar: 'נ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'n_shva',
            symbol: 'נְ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '14_nun_main_n_shva',
            words: [
              HebrewWord(id: 'nemala', textNikud: 'נְמָלָה', emoji: '🐜', targetBaseChar: 'נ', preferRafeOrMiddle: false),
              HebrewWord(id: 'nesicha', textNikud: 'נְסִיכָה', emoji: '👸', targetBaseChar: 'נ', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 15,
    id: '15_samech',
    letter: 'ס',
    nameNikud: 'סָמֶךְ',
    isFinal: false,
    accentColor: _colorAt(14),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ס',
        forms: [
          NikudForm(
            id: 'sa',
            symbol: 'סָ / סַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '15_samech_main_sa',
            words: [
              HebrewWord(id: 'sal', textNikud: 'סַל', emoji: '🧺', targetBaseChar: 'ס', preferRafeOrMiddle: false),
              HebrewWord(id: 'saba', textNikud: 'סַבָּא', emoji: '👴', targetBaseChar: 'ס', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'se',
            symbol: 'סֵ / סֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '15_samech_main_se',
            words: [
              HebrewWord(id: 'sefer', textNikud: 'סֵפֶר', emoji: '📚', targetBaseChar: 'ס', preferRafeOrMiddle: false),
              HebrewWord(id: 'seret', textNikud: 'סֶרֶט', emoji: '🎀', targetBaseChar: 'ס', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'si',
            symbol: 'סִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '15_samech_main_si',
            words: [
              HebrewWord(id: 'sira', textNikud: 'סִירָה', emoji: '⛵', targetBaseChar: 'ס', preferRafeOrMiddle: false),
              HebrewWord(id: 'sir', textNikud: 'סִיר', emoji: '🍲', targetBaseChar: 'ס', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'so',
            symbol: 'סוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '15_samech_main_so',
            words: [
              HebrewWord(id: 'solela', textNikud: 'סוֹלְלָה', emoji: '🔋', targetBaseChar: 'ס', preferRafeOrMiddle: false),
              HebrewWord(id: 'sod', textNikud: 'סוֹד', emoji: '🤫', targetBaseChar: 'ס', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'su',
            symbol: 'סֻ / סוּ',
            nikudName: 'קֻבּוּץ / שׁוּרוּק',
            syllableAudioId: '15_samech_main_su',
            words: [
              HebrewWord(id: 'sus', textNikud: 'סוּס', emoji: '🐴', targetBaseChar: 'ס', preferRafeOrMiddle: false),
              HebrewWord(id: 'sukariya', textNikud: 'סֻכָּרִיָּה', emoji: '🍬', targetBaseChar: 'ס', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 's_shva',
            symbol: 'סְ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '15_samech_main_s_shva',
            words: [
              HebrewWord(id: 'svivon', textNikud: 'סְבִיבוֹן', emoji: '🪀', targetBaseChar: 'ס', preferRafeOrMiddle: false),
              HebrewWord(id: 'snai', textNikud: 'סְנָאִי', emoji: '🐿️', targetBaseChar: 'ס', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 16,
    id: '16_ayin',
    letter: 'ע',
    nameNikud: 'עַיִן',
    isFinal: false,
    accentColor: _colorAt(15),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ע',
        forms: [
          NikudForm(
            id: 'aa',
            symbol: 'עָ / עַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '16_ayin_main_aa',
            words: [
              HebrewWord(id: 'achbar', textNikud: 'עַכְבָּר', emoji: '🐭', targetBaseChar: 'ע', preferRafeOrMiddle: false),
              HebrewWord(id: 'anan_a', textNikud: 'עָנָן', emoji: '☁️', targetBaseChar: 'ע', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ae',
            symbol: 'עֵ / עֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '16_ayin_main_ae',
            words: [
              HebrewWord(id: 'ets_a', textNikud: 'עֵץ', emoji: '🌳', targetBaseChar: 'ע', preferRafeOrMiddle: false),
              HebrewWord(id: 'ez', textNikud: 'עֵז', emoji: '🐐', targetBaseChar: 'ע', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ai',
            symbol: 'עִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '16_ayin_main_ai',
            words: [
              HebrewWord(id: 'iparon', textNikud: 'עִפָּרוֹן', emoji: '✏️', targetBaseChar: 'ע', preferRafeOrMiddle: false),
              HebrewWord(id: 'ir', textNikud: 'עִיר', emoji: '🏙️', targetBaseChar: 'ע', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ao',
            symbol: 'עוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '16_ayin_main_ao',
            words: [
              HebrewWord(id: 'olam', textNikud: 'עוֹלָם', emoji: '🌍', targetBaseChar: 'ע', preferRafeOrMiddle: false),
              HebrewWord(id: 'of', textNikud: 'עוֹף', emoji: '🐔', targetBaseChar: 'ע', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'au',
            symbol: 'עוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '16_ayin_main_au',
            words: [
              HebrewWord(id: 'uga', textNikud: 'עוּגָה', emoji: '🎂', targetBaseChar: 'ע', preferRafeOrMiddle: false),
              HebrewWord(id: 'ugiya', textNikud: 'עוּגִיָּה', emoji: '🍪', targetBaseChar: 'ע', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'a_chataf',
            symbol: 'עֲ',
            nikudName: 'חֲטַף־פַּתַח',
            syllableAudioId: '16_ayin_main_a_chataf',
            words: [
              HebrewWord(id: 'agala', textNikud: 'עֲגָלָה', emoji: '🛒', targetBaseChar: 'ע', preferRafeOrMiddle: false),
              HebrewWord(id: 'afifon', textNikud: 'עֲפִיפוֹן', emoji: '🪁', targetBaseChar: 'ע', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 17,
    id: '17_pe',
    letter: 'פ',
    nameNikud: 'פֵּא',
    isFinal: false,
    accentColor: _colorAt(16),
    variants: const [
      PronunciationVariant(
        id: 'dagesh',
        label: 'פּ דְּגוּשָׁה',
        forms: [
          NikudForm(
            id: 'pa',
            symbol: 'פָּ / פַּ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '17_pe_dagesh_pa',
            words: [
              HebrewWord(id: 'parpar', textNikud: 'פַּרְפַּר', emoji: '🦋', targetBaseChar: 'פ', preferRafeOrMiddle: false),
              HebrewWord(id: 'para', textNikud: 'פָּרָה', emoji: '🐄', targetBaseChar: 'פ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'pe',
            symbol: 'פֵּ / פֶּ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '17_pe_dagesh_pe',
            words: [
              HebrewWord(id: 'perach', textNikud: 'פֶּרַח', emoji: '🌸', targetBaseChar: 'פ', preferRafeOrMiddle: false),
              HebrewWord(id: 'perot', textNikud: 'פֵּרוֹת', emoji: '🍇', targetBaseChar: 'פ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'pi',
            symbol: 'פִּ',
            nikudName: 'חִירִיק',
            syllableAudioId: '17_pe_dagesh_pi',
            words: [
              HebrewWord(id: 'pil', textNikud: 'פִּיל', emoji: '🐘', targetBaseChar: 'פ', preferRafeOrMiddle: false),
              HebrewWord(id: 'pitsa', textNikud: 'פִּיצָה', emoji: '🍕', targetBaseChar: 'פ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'po',
            symbol: 'פּוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '17_pe_dagesh_po',
            words: [
              HebrewWord(id: 'popkorn', textNikud: 'פּוֹפְּקוֹרְן', emoji: '🍿', targetBaseChar: 'פ', preferRafeOrMiddle: false),
              HebrewWord(id: 'poni', textNikud: 'פּוֹנִי', emoji: '🐴', targetBaseChar: 'פ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'pu',
            symbol: 'פּוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '17_pe_dagesh_pu',
            words: [
              HebrewWord(id: 'puch_p', textNikud: 'פּוּךְ', emoji: '🛏️', targetBaseChar: 'פ', preferRafeOrMiddle: false),
              HebrewWord(id: 'purim', textNikud: 'פּוּרִים', emoji: '🎭', targetBaseChar: 'פ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'p_shva',
            symbol: 'פְּ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '17_pe_dagesh_p_shva',
            words: [
              HebrewWord(id: 'prachim_p', textNikud: 'פְּרָחִים', emoji: '💐', targetBaseChar: 'פ', preferRafeOrMiddle: false),
              HebrewWord(id: 'psanter', textNikud: 'פְּסַנְתֵּר', emoji: '🎹', targetBaseChar: 'פ', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
      PronunciationVariant(
        id: 'rafe',
        label: 'פ רְפוּיָה',
        forms: [
          NikudForm(
            id: 'fa',
            symbol: 'פָ / פַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '17_pe_rafe_fa',
            words: [
              HebrewWord(id: 'kfafa_f', textNikud: 'כְּפָפָה', emoji: '🧤', targetBaseChar: 'פ', preferRafeOrMiddle: true),
              HebrewWord(id: 'jirafa', textNikud: 'גִּ׳ירָפָה', emoji: '🦒', targetBaseChar: 'פ', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'fe',
            symbol: 'פֵ / פֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '17_pe_rafe_fe',
            words: [
              HebrewWord(id: 'sefer_f', textNikud: 'סֵפֶר', emoji: '📚', targetBaseChar: 'פ', preferRafeOrMiddle: true),
              HebrewWord(id: 'kafe', textNikud: 'קָפֶה', emoji: '☕', targetBaseChar: 'פ', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'fi',
            symbol: 'פִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '17_pe_rafe_fi',
            words: [
              HebrewWord(id: 'sfina', textNikud: 'סְפִינָה', emoji: '🚢', targetBaseChar: 'פ', preferRafeOrMiddle: true),
              HebrewWord(id: 'afifon_f', textNikud: 'עֲפִיפוֹן', emoji: '🪁', targetBaseChar: 'פ', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'fo',
            symbol: 'פוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '17_pe_rafe_fo',
            words: [
              HebrewWord(id: 'telefon_f', textNikud: 'טֶלֶפוֹן', emoji: '📞', targetBaseChar: 'פ', preferRafeOrMiddle: true),
              HebrewWord(id: 'melafefon_f', textNikud: 'מְלָפְפוֹן', emoji: '🥒', targetBaseChar: 'פ', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'fu',
            symbol: 'פוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '17_pe_rafe_fu',
            words: [
              HebrewWord(id: 'afuna', textNikud: 'אֲפוּנָה', emoji: '🫛', targetBaseChar: 'פ', preferRafeOrMiddle: true),
              HebrewWord(id: 'kaful', textNikud: 'כָּפוּל', emoji: '✖️', targetBaseChar: 'פ', preferRafeOrMiddle: true),
            ],
          ),
          NikudForm(
            id: 'f_shva',
            symbol: 'פְ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '17_pe_rafe_f_shva',
            words: [
              HebrewWord(id: 'efroach_f', textNikud: 'אֶפְרוֹחַ', emoji: '🐥', targetBaseChar: 'פ', preferRafeOrMiddle: true),
              HebrewWord(id: 'kaftor', textNikud: 'כַּפְתּוֹר', emoji: '🔘', targetBaseChar: 'פ', preferRafeOrMiddle: true),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 18,
    id: '18_tsadi',
    letter: 'צ',
    nameNikud: 'צַדִּי',
    isFinal: false,
    accentColor: _colorAt(17),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'צ',
        forms: [
          NikudForm(
            id: 'tsa',
            symbol: 'צָ / צַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '18_tsadi_main_tsa',
            words: [
              HebrewWord(id: 'tsav', textNikud: 'צָב', emoji: '🐢', targetBaseChar: 'צ', preferRafeOrMiddle: false),
              HebrewWord(id: 'tsalachat', textNikud: 'צַלַּחַת', emoji: '🍽️', targetBaseChar: 'צ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'tse',
            symbol: 'צֵ / צֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '18_tsadi_main_tse',
            words: [
              HebrewWord(id: 'tseva', textNikud: 'צֶבַע', emoji: '🎨', targetBaseChar: 'צ', preferRafeOrMiddle: false),
              HebrewWord(id: 'tsel', textNikud: 'צֵל', emoji: '🌴', targetBaseChar: 'צ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'tsi',
            symbol: 'צִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '18_tsadi_main_tsi',
            words: [
              HebrewWord(id: 'tsipor', textNikud: 'צִפּוֹר', emoji: '🐦', targetBaseChar: 'צ', preferRafeOrMiddle: false),
              HebrewWord(id: 'tsiyur', textNikud: 'צִיּוּר', emoji: '🖼️', targetBaseChar: 'צ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'tso',
            symbol: 'צוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '18_tsadi_main_tso',
            words: [
              HebrewWord(id: 'tsolelet', textNikud: 'צוֹלֶלֶת', emoji: '🤿', targetBaseChar: 'צ', preferRafeOrMiddle: false),
              HebrewWord(id: 'tsofe', textNikud: 'צוֹפֶה', emoji: '🔭', targetBaseChar: 'צ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'tsu',
            symbol: 'צוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '18_tsadi_main_tsu',
            words: [
              HebrewWord(id: 'tsuk', textNikud: 'צוּק', emoji: '🪨', targetBaseChar: 'צ', preferRafeOrMiddle: false),
              HebrewWord(id: 'tsura', textNikud: 'צוּרָה', emoji: '🔷', targetBaseChar: 'צ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ts_shva',
            symbol: 'צְ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '18_tsadi_main_ts_shva',
            words: [
              HebrewWord(id: 'tsfardea', textNikud: 'צְפַרְדֵּעַ', emoji: '🐸', targetBaseChar: 'צ', preferRafeOrMiddle: false),
              HebrewWord(id: 'tsmachim', textNikud: 'צְמָחִים', emoji: '🌱', targetBaseChar: 'צ', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 19,
    id: '19_kof',
    letter: 'ק',
    nameNikud: 'קוֹף',
    isFinal: false,
    accentColor: _colorAt(18),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ק',
        forms: [
          NikudForm(
            id: 'ka',
            symbol: 'קָ / קַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '19_kof_main_ka',
            words: [
              HebrewWord(id: 'kayits', textNikud: 'קַיִץ', emoji: '☀️', targetBaseChar: 'ק', preferRafeOrMiddle: false),
              HebrewWord(id: 'kalmar', textNikud: 'קַלְמָר', emoji: '✏️', targetBaseChar: 'ק', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ke',
            symbol: 'קֵ / קֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '19_kof_main_ke',
            words: [
              HebrewWord(id: 'keshet', textNikud: 'קֶשֶׁת', emoji: '🌈', targetBaseChar: 'ק', preferRafeOrMiddle: false),
              HebrewWord(id: 'kerach', textNikud: 'קֶרַח', emoji: '🧊', targetBaseChar: 'ק', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ki',
            symbol: 'קִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '19_kof_main_ki',
            words: [
              HebrewWord(id: 'kipod', textNikud: 'קִפּוֹד', emoji: '🦔', targetBaseChar: 'ק', preferRafeOrMiddle: false),
              HebrewWord(id: 'kir', textNikud: 'קִיר', emoji: '🧱', targetBaseChar: 'ק', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ko',
            symbol: 'קוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '19_kof_main_ko',
            words: [
              HebrewWord(id: 'kof_monkey', textNikud: 'קוֹף', emoji: '🐒', targetBaseChar: 'ק', preferRafeOrMiddle: false),
              HebrewWord(id: 'kol', textNikud: 'קוֹל', emoji: '🔊', targetBaseChar: 'ק', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ku',
            symbol: 'קֻ / קוּ',
            nikudName: 'קֻבּוּץ / שׁוּרוּק',
            syllableAudioId: '19_kof_main_ku',
            words: [
              HebrewWord(id: 'kubiya', textNikud: 'קֻבִּיָּה', emoji: '🎲', targetBaseChar: 'ק', preferRafeOrMiddle: false),
              HebrewWord(id: 'kumkum', textNikud: 'קוּמְקוּם', emoji: '🫖', targetBaseChar: 'ק', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'k_shva',
            symbol: 'קְ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '19_kof_main_k_shva',
            words: [
              HebrewWord(id: 'keara', textNikud: 'קְעָרָה', emoji: '🥣', targetBaseChar: 'ק', preferRafeOrMiddle: false),
              HebrewWord(id: 'kfitsa', textNikud: 'קְפִיצָה', emoji: '🤸', targetBaseChar: 'ק', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 20,
    id: '20_resh',
    letter: 'ר',
    nameNikud: 'רֵישׁ',
    isFinal: false,
    accentColor: _colorAt(19),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ר',
        forms: [
          NikudForm(
            id: 'ra',
            symbol: 'רָ / רַ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '20_resh_main_ra',
            words: [
              HebrewWord(id: 'rakevet', textNikud: 'רַכֶּבֶת', emoji: '🚂', targetBaseChar: 'ר', preferRafeOrMiddle: false),
              HebrewWord(id: 'ramzor', textNikud: 'רַמְזוֹר', emoji: '🚦', targetBaseChar: 'ר', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 're',
            symbol: 'רֵ / רֶ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '20_resh_main_re',
            words: [
              HebrewWord(id: 'regel', textNikud: 'רֶגֶל', emoji: '🦶', targetBaseChar: 'ר', preferRafeOrMiddle: false),
              HebrewWord(id: 'reshet', textNikud: 'רֶשֶׁת', emoji: '🕸️', targetBaseChar: 'ר', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ri',
            symbol: 'רִ',
            nikudName: 'חִירִיק',
            syllableAudioId: '20_resh_main_ri',
            words: [
              HebrewWord(id: 'rimon', textNikud: 'רִמּוֹן', emoji: '🍎', targetBaseChar: 'ר', preferRafeOrMiddle: false),
              HebrewWord(id: 'rikud', textNikud: 'רִקּוּד', emoji: '💃', targetBaseChar: 'ר', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ro',
            symbol: 'רוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '20_resh_main_ro',
            words: [
              HebrewWord(id: 'robot', textNikud: 'רוֹבּוֹט', emoji: '🤖', targetBaseChar: 'ר', preferRafeOrMiddle: false),
              HebrewWord(id: 'rofe', textNikud: 'רוֹפֵא', emoji: '👨‍⚕️', targetBaseChar: 'ר', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ru',
            symbol: 'רֻ / רוּ',
            nikudName: 'קֻבּוּץ / שׁוּרוּק',
            syllableAudioId: '20_resh_main_ru',
            words: [
              HebrewWord(id: 'ruach', textNikud: 'רוּחַ', emoji: '🌬️', targetBaseChar: 'ר', preferRafeOrMiddle: false),
              HebrewWord(id: 'ruchsan', textNikud: 'רֻכְסָן', emoji: '🧥', targetBaseChar: 'ר', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'r_shva',
            symbol: 'רְ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '20_resh_main_r_shva',
            words: [
              HebrewWord(id: 'rechov', textNikud: 'רְחוֹב', emoji: '🏘️', targetBaseChar: 'ר', preferRafeOrMiddle: false),
              HebrewWord(id: 'refua', textNikud: 'רְפוּאָה', emoji: '🩺', targetBaseChar: 'ר', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 21,
    id: '21_shin',
    letter: 'ש',
    nameNikud: 'שִׁין',
    isFinal: false,
    accentColor: _colorAt(20),
    variants: const [
      PronunciationVariant(
        id: 'shin_right',
        label: 'שׁ יְמָנִית',
        forms: [
          NikudForm(
            id: 'sha',
            symbol: 'שָׁ / שַׁ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '21_shin_shin_right_sha',
            words: [
              HebrewWord(id: 'shalom_sh', textNikud: 'שָׁלוֹם', emoji: '👋', targetBaseChar: 'ש', preferRafeOrMiddle: false),
              HebrewWord(id: 'shaon', textNikud: 'שָׁעוֹן', emoji: '⏰', targetBaseChar: 'ש', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'she',
            symbol: 'שֵׁ / שֶׁ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '21_shin_shin_right_she',
            words: [
              HebrewWord(id: 'shemesh', textNikud: 'שֶׁמֶשׁ', emoji: '☀️', targetBaseChar: 'ש', preferRafeOrMiddle: false),
              HebrewWord(id: 'sheleg', textNikud: 'שֶׁלֶג', emoji: '❄️', targetBaseChar: 'ש', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'shi',
            symbol: 'שִׁ',
            nikudName: 'חִירִיק',
            syllableAudioId: '21_shin_shin_right_shi',
            words: [
              HebrewWord(id: 'shir', textNikud: 'שִׁיר', emoji: '🎤', targetBaseChar: 'ש', preferRafeOrMiddle: false),
              HebrewWord(id: 'shinayim', textNikud: 'שִׁנַּיִם', emoji: '🦷', targetBaseChar: 'ש', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'sho',
            symbol: 'שׁוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '21_shin_shin_right_sho',
            words: [
              HebrewWord(id: 'shokolad', textNikud: 'שׁוֹקוֹלָד', emoji: '🍫', targetBaseChar: 'ש', preferRafeOrMiddle: false),
              HebrewWord(id: 'shoter', textNikud: 'שׁוֹטֵר', emoji: '👮', targetBaseChar: 'ש', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'shu',
            symbol: 'שֻׁ / שׁוּ',
            nikudName: 'קֻבּוּץ / שׁוּרוּק',
            syllableAudioId: '21_shin_shin_right_shu',
            words: [
              HebrewWord(id: 'shual', textNikud: 'שׁוּעָל', emoji: '🦊', targetBaseChar: 'ש', preferRafeOrMiddle: false),
              HebrewWord(id: 'shulchan', textNikud: 'שֻׁלְחָן', emoji: '🪑', targetBaseChar: 'ש', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'sh_shva',
            symbol: 'שְׁ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '21_shin_shin_right_sh_shva',
            words: [
              HebrewWord(id: 'shmamit', textNikud: 'שְׁמָמִית', emoji: '🦎', targetBaseChar: 'ש', preferRafeOrMiddle: false),
              HebrewWord(id: 'shkia', textNikud: 'שְׁקִיעָה', emoji: '🌇', targetBaseChar: 'ש', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
      PronunciationVariant(
        id: 'sin_left',
        label: 'שׂ שְׂמָאלִית',
        forms: [
          NikudForm(
            id: 'sa',
            symbol: 'שָׂ / שַׂ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '21_shin_sin_left_sa',
            words: [
              HebrewWord(id: 'sade', textNikud: 'שָׂדֶה', emoji: '🌾', targetBaseChar: 'ש', preferRafeOrMiddle: false),
              HebrewWord(id: 'sakit', textNikud: 'שַׂקִּית', emoji: '🛍️', targetBaseChar: 'ש', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'se',
            symbol: 'שֵׂ / שֶׂ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '21_shin_sin_left_se',
            words: [
              HebrewWord(id: 'sear', textNikud: 'שֵׂעָר', emoji: '💇', targetBaseChar: 'ש', preferRafeOrMiddle: false),
              HebrewWord(id: 'se_lamb', textNikud: 'שֶׂה', emoji: '🐑', targetBaseChar: 'ש', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'si',
            symbol: 'שִׂ',
            nikudName: 'חִירִיק',
            syllableAudioId: '21_shin_sin_left_si',
            words: [
              HebrewWord(id: 'simla', textNikud: 'שִׂמְלָה', emoji: '👗', targetBaseChar: 'ש', preferRafeOrMiddle: false),
              HebrewWord(id: 'simcha', textNikud: 'שִׂמְחָה', emoji: '🎉', targetBaseChar: 'ש', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'so',
            symbol: 'שׂוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '21_shin_sin_left_so',
            words: [
              HebrewWord(id: 'soche', textNikud: 'שׂוֹחֶה', emoji: '🏊', targetBaseChar: 'ש', preferRafeOrMiddle: false),
              HebrewWord(id: 'sova', textNikud: 'שׂוֹבַע', emoji: '🍽️', targetBaseChar: 'ש', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'su',
            symbol: 'שׂוּ',
            nikudName: 'שׁוּרוּק',
            syllableAudioId: '21_shin_sin_left_su',
            words: [
              HebrewWord(id: 'sumsum', textNikud: 'שׂוּמְשׁוּם', emoji: '🥯', targetBaseChar: 'ש', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 's_shva',
            symbol: 'שְׂ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '21_shin_sin_left_s_shva',
            words: [
              HebrewWord(id: 'smicha', textNikud: 'שְׂמִיכָה', emoji: '🛏️', targetBaseChar: 'ש', preferRafeOrMiddle: false),
              HebrewWord(id: 'sroch', textNikud: 'שְׂרוֹךְ', emoji: '👟', targetBaseChar: 'ש', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 22,
    id: '22_tav',
    letter: 'ת',
    nameNikud: 'תָּו',
    isFinal: false,
    accentColor: _colorAt(21),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ת',
        forms: [
          NikudForm(
            id: 'ta',
            symbol: 'תָּ / תַּ',
            nikudName: 'קָמָץ / פַּתַח',
            syllableAudioId: '22_tav_main_ta',
            words: [
              HebrewWord(id: 'tapuach', textNikud: 'תַּפּוּחַ', emoji: '🍎', targetBaseChar: 'ת', preferRafeOrMiddle: false),
              HebrewWord(id: 'tarnegol', textNikud: 'תַּרְנְגוֹל', emoji: '🐓', targetBaseChar: 'ת', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'te',
            symbol: 'תֵּ / תֶּ',
            nikudName: 'צֵירֵי / סֶגּוֹל',
            syllableAudioId: '22_tav_main_te',
            words: [
              HebrewWord(id: 'te_drink', textNikud: 'תֵּה', emoji: '🍵', targetBaseChar: 'ת', preferRafeOrMiddle: false),
              HebrewWord(id: 'teva_box', textNikud: 'תֵּבָה', emoji: '📦', targetBaseChar: 'ת', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ti',
            symbol: 'תִּ',
            nikudName: 'חִירִיק',
            syllableAudioId: '22_tav_main_ti',
            words: [
              HebrewWord(id: 'tinok', textNikud: 'תִּינוֹק', emoji: '👶', targetBaseChar: 'ת', preferRafeOrMiddle: false),
              HebrewWord(id: 'tik', textNikud: 'תִּיק', emoji: '🎒', targetBaseChar: 'ת', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'to',
            symbol: 'תֹּ / תּוֹ',
            nikudName: 'חוֹלָם',
            syllableAudioId: '22_tav_main_to',
            words: [
              HebrewWord(id: 'tof_t', textNikud: 'תֹּף', emoji: '🥁', targetBaseChar: 'ת', preferRafeOrMiddle: false),
              HebrewWord(id: 'tolaat', textNikud: 'תּוֹלַעַת', emoji: '🐛', targetBaseChar: 'ת', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'tu',
            symbol: 'תֻּ / תּוּ',
            nikudName: 'קֻבּוּץ / שׁוּרוּק',
            syllableAudioId: '22_tav_main_tu',
            words: [
              HebrewWord(id: 'tut', textNikud: 'תּוּת', emoji: '🍓', targetBaseChar: 'ת', preferRafeOrMiddle: false),
              HebrewWord(id: 'tuki', textNikud: 'תֻּכִּי', emoji: '🦜', targetBaseChar: 'ת', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 't_shva',
            symbol: 'תְּ',
            nikudName: 'שְׁוָא',
            syllableAudioId: '22_tav_main_t_shva',
            words: [
              HebrewWord(id: 'tmanun', textNikud: 'תְּמָנוּן', emoji: '🐙', targetBaseChar: 'ת', preferRafeOrMiddle: false),
              HebrewWord(id: 'tmuna', textNikud: 'תְּמוּנָה', emoji: '🖼️', targetBaseChar: 'ת', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
  HebrewLetter(
    order: 23,
    id: '23_khaf_sofit',
    letter: 'ך',
    nameNikud: 'כַּף סוֹפִית',
    isFinal: true,
    regularPair: 'כ',
    accentColor: const Color(0xFF7B1FA2),
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ך סוֹפִית',
        forms: [
          NikudForm(
            id: 'kh_shva',
            symbol: 'ךְ',
            nikudName: 'שְׁוָא סוֹפִי',
            syllableAudioId: '23_khaf_sofit_main_kh_shva',
            words: [
              HebrewWord(id: 'melech', textNikud: 'מֶלֶךְ', emoji: '👑', targetBaseChar: 'ך', preferRafeOrMiddle: false),
              HebrewWord(id: 'derech', textNikud: 'דֶּרֶךְ', emoji: '🛤️', targetBaseChar: 'ך', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'kha_kamats',
            symbol: 'ךָ',
            nikudName: 'קָמָץ בְּ־ךָ',
            syllableAudioId: '23_khaf_sofit_main_kha_kamats',
            words: [
              HebrewWord(id: 'shelcha', textNikud: 'שֶׁלְּךָ', emoji: '🎁', targetBaseChar: 'ך', preferRafeOrMiddle: false),
              HebrewWord(id: 'lecha', textNikud: 'לְךָ', emoji: '🤲', targetBaseChar: 'ך', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ikh',
            symbol: '־ִיךְ',
            nikudName: 'חִירִיק + ךְ',
            syllableAudioId: '23_khaf_sofit_main_ikh',
            words: [
              HebrewWord(id: 'nasich', textNikud: 'נָסִיךְ', emoji: '🤴', targetBaseChar: 'ך', preferRafeOrMiddle: false),
              HebrewWord(id: 'mamshich', textNikud: 'מַמְשִׁיךְ', emoji: '➡️', targetBaseChar: 'ך', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'okh',
            symbol: '־וֹךְ / ־ֹךְ',
            nikudName: 'חוֹלָם + ךְ',
            syllableAudioId: '23_khaf_sofit_main_okh',
            words: [
              HebrewWord(id: 'aroch', textNikud: 'אָרֹךְ', emoji: '📏', targetBaseChar: 'ך', preferRafeOrMiddle: false),
              HebrewWord(id: 'betoch', textNikud: 'בְּתוֹךְ', emoji: '📦', targetBaseChar: 'ך', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ukh',
            symbol: '־וּךְ',
            nikudName: 'שׁוּרוּק + ךְ',
            syllableAudioId: '23_khaf_sofit_main_ukh',
            words: [
              HebrewWord(id: 'chiyuch', textNikud: 'חִיּוּךְ', emoji: '😊', targetBaseChar: 'ך', preferRafeOrMiddle: false),
              HebrewWord(id: 'puch', textNikud: 'פּוּךְ', emoji: '🛏️', targetBaseChar: 'ך', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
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
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ם סוֹפִית',
        forms: [
          NikudForm(
            id: 'am',
            symbol: '־ָם / ־ַם',
            nikudName: 'קָמָץ / פַּתַח + ם',
            syllableAudioId: '24_mem_sofit_main_am',
            words: [
              HebrewWord(id: 'yam_yod', textNikud: 'יָם', emoji: '🌊', targetBaseChar: 'ם', preferRafeOrMiddle: false),
              HebrewWord(id: 'agam', textNikud: 'אֲגַם', emoji: '🦆', targetBaseChar: 'ם', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'em',
            symbol: '־ֵם / ־ֶם',
            nikudName: 'צֵירֵי / סֶגּוֹל + ם',
            syllableAudioId: '24_mem_sofit_main_em',
            words: [
              HebrewWord(id: 'lechem', textNikud: 'לֶחֶם', emoji: '🍞', targetBaseChar: 'ם', preferRafeOrMiddle: false),
              HebrewWord(id: 'kesem', textNikud: 'קֶסֶם', emoji: '🪄', targetBaseChar: 'ם', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'im',
            symbol: '־ִים',
            nikudName: 'חִירִיק + ם',
            syllableAudioId: '24_mem_sofit_main_im',
            words: [
              HebrewWord(id: 'kochavim', textNikud: 'כּוֹכָבִים', emoji: '⭐', targetBaseChar: 'ם', preferRafeOrMiddle: false),
              HebrewWord(id: 'prachim', textNikud: 'פְּרָחִים', emoji: '🌸', targetBaseChar: 'ם', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'om',
            symbol: '־וֹם',
            nikudName: 'חוֹלָם + ם',
            syllableAudioId: '24_mem_sofit_main_om',
            words: [
              HebrewWord(id: 'shalom', textNikud: 'שָׁלוֹם', emoji: '👋', targetBaseChar: 'ם', preferRafeOrMiddle: false),
              HebrewWord(id: 'yahalom', textNikud: 'יַהֲלוֹם', emoji: '💎', targetBaseChar: 'ם', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'um',
            symbol: '־וּם',
            nikudName: 'שׁוּרוּק + ם',
            syllableAudioId: '24_mem_sofit_main_um',
            words: [
              HebrewWord(id: 'chum_m', textNikud: 'חוּם', emoji: '🐻', targetBaseChar: 'ם', preferRafeOrMiddle: false),
              HebrewWord(id: 'shum', textNikud: 'שׁוּם', emoji: '🧄', targetBaseChar: 'ם', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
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
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ן סוֹפִית',
        forms: [
          NikudForm(
            id: 'an',
            symbol: '־ָן / ־ַן',
            nikudName: 'קָמָץ / פַּתַח + ן',
            syllableAudioId: '25_nun_sofit_main_an',
            words: [
              HebrewWord(id: 'anan', textNikud: 'עָנָן', emoji: '☁️', targetBaseChar: 'ן', preferRafeOrMiddle: false),
              HebrewWord(id: 'shafan', textNikud: 'שָׁפָן', emoji: '🐇', targetBaseChar: 'ן', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'en',
            symbol: '־ֵן / ־ֶן',
            nikudName: 'צֵירֵי / סֶגּוֹל + ן',
            syllableAudioId: '25_nun_sofit_main_en',
            words: [
              HebrewWord(id: 'shen', textNikud: 'שֵׁן', emoji: '🦷', targetBaseChar: 'ן', preferRafeOrMiddle: false),
              HebrewWord(id: 'ken', textNikud: 'קֵן', emoji: '🪺', targetBaseChar: 'ן', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'in',
            symbol: '־ִין',
            nikudName: 'חִירִיק + ן',
            syllableAudioId: '25_nun_sofit_main_in',
            words: [
              HebrewWord(id: 'pingvin', textNikud: 'פִּינְגְּוִין', emoji: '🐧', targetBaseChar: 'ן', preferRafeOrMiddle: false),
              HebrewWord(id: 'dolfin_n', textNikud: 'דּוֹלְפִין', emoji: '🐬', targetBaseChar: 'ן', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'on',
            symbol: '־וֹן',
            nikudName: 'חוֹלָם + ן',
            syllableAudioId: '25_nun_sofit_main_on',
            words: [
              HebrewWord(id: 'balon_n', textNikud: 'בַּלּוֹן', emoji: '🎈', targetBaseChar: 'ן', preferRafeOrMiddle: false),
              HebrewWord(id: 'paamon', textNikud: 'פַּעֲמוֹן', emoji: '🔔', targetBaseChar: 'ן', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'un',
            symbol: '־וּן',
            nikudName: 'שׁוּרוּק + ן',
            syllableAudioId: '25_nun_sofit_main_un',
            words: [
              HebrewWord(id: 'tmanun_n', textNikud: 'תְּמָנוּן', emoji: '🐙', targetBaseChar: 'ן', preferRafeOrMiddle: false),
              HebrewWord(id: 'nigun', textNikud: 'נִגּוּן', emoji: '🎶', targetBaseChar: 'ן', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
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
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ף סוֹפִית',
        forms: [
          NikudForm(
            id: 'af',
            symbol: '־ָף / ־ַף',
            nikudName: 'קָמָץ / פַּתַח + ף',
            syllableAudioId: '26_pe_sofit_main_af',
            words: [
              HebrewWord(id: 'karnaf', textNikud: 'קַרְנַף', emoji: '🦏', targetBaseChar: 'ף', preferRafeOrMiddle: false),
              HebrewWord(id: 'kanaf', textNikud: 'כָּנָף', emoji: '🪽', targetBaseChar: 'ף', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ef',
            symbol: '־ֵף / ־ֶף',
            nikudName: 'צֵירֵי / סֶגּוֹל + ף',
            syllableAudioId: '26_pe_sofit_main_ef',
            words: [
              HebrewWord(id: 'atalef', textNikud: 'עֲטַלֵּף', emoji: '🦇', targetBaseChar: 'ף', preferRafeOrMiddle: false),
              HebrewWord(id: 'keif', textNikud: 'כֵּיף', emoji: '🙌', targetBaseChar: 'ף', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'if',
            symbol: '־ִיף',
            nikudName: 'חִירִיק + ף',
            syllableAudioId: '26_pe_sofit_main_if',
            words: [
              HebrewWord(id: 'katif', textNikud: 'קָטִיף', emoji: '🍓', targetBaseChar: 'ף', preferRafeOrMiddle: false),
              HebrewWord(id: 'charif', textNikud: 'חָרִיף', emoji: '🌶️', targetBaseChar: 'ף', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'of',
            symbol: '־וֹף / ־ֹף',
            nikudName: 'חוֹלָם + ף',
            syllableAudioId: '26_pe_sofit_main_of',
            words: [
              HebrewWord(id: 'tof', textNikud: 'תֹּף', emoji: '🥁', targetBaseChar: 'ף', preferRafeOrMiddle: false),
              HebrewWord(id: 'chof', textNikud: 'חוֹף', emoji: '🏖️', targetBaseChar: 'ף', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'uf',
            symbol: '־וּף',
            nikudName: 'שׁוּרוּק + ף',
            syllableAudioId: '26_pe_sofit_main_uf',
            words: [
              HebrewWord(id: 'yanshuf_f', textNikud: 'יַנְשׁוּף', emoji: '🦉', targetBaseChar: 'ף', preferRafeOrMiddle: false),
              HebrewWord(id: 'partsuf', textNikud: 'פַּרְצוּף', emoji: '😄', targetBaseChar: 'ף', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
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
    variants: const [
      PronunciationVariant(
        id: 'main',
        label: 'ץ סוֹפִית',
        forms: [
          NikudForm(
            id: 'ats',
            symbol: '־ָץ / ־ַץ',
            nikudName: 'קָמָץ / פַּתַח + ץ',
            syllableAudioId: '27_tsadi_sofit_main_ats',
            words: [
              HebrewWord(id: 'rats', textNikud: 'רָץ', emoji: '🏃', targetBaseChar: 'ץ', preferRafeOrMiddle: false),
              HebrewWord(id: 'kafats', textNikud: 'קָפַץ', emoji: '🦘', targetBaseChar: 'ץ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ets',
            symbol: '־ֵץ',
            nikudName: 'צֵירֵי + ץ',
            syllableAudioId: '27_tsadi_sofit_main_ets',
            words: [
              HebrewWord(id: 'ets', textNikud: 'עֵץ', emoji: '🌳', targetBaseChar: 'ץ', preferRafeOrMiddle: false),
              HebrewWord(id: 'chets_ts', textNikud: 'חֵץ', emoji: '🎯', targetBaseChar: 'ץ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'its',
            symbol: '־ִיץ',
            nikudName: 'חִירִיק + ץ',
            syllableAudioId: '27_tsadi_sofit_main_its',
            words: [
              HebrewWord(id: 'mits', textNikud: 'מִיץ', emoji: '🧃', targetBaseChar: 'ץ', preferRafeOrMiddle: false),
              HebrewWord(id: 'atsits', textNikud: 'עָצִיץ', emoji: '🪴', targetBaseChar: 'ץ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'ots',
            symbol: '־וֹץ / ־ֹץ',
            nikudName: 'חוֹלָם + ץ',
            syllableAudioId: '27_tsadi_sofit_main_ots',
            words: [
              HebrewWord(id: 'bots', textNikud: 'בֹּץ', emoji: '🥾', targetBaseChar: 'ץ', preferRafeOrMiddle: false),
              HebrewWord(id: 'kots', textNikud: 'קוֹץ', emoji: '🌵', targetBaseChar: 'ץ', preferRafeOrMiddle: false),
            ],
          ),
          NikudForm(
            id: 'uts',
            symbol: '־וּץ',
            nikudName: 'שׁוּרוּק + ץ',
            syllableAudioId: '27_tsadi_sofit_main_uts',
            words: [
              HebrewWord(id: 'chamuts', textNikud: 'חָמוּץ', emoji: '🍋', targetBaseChar: 'ץ', preferRafeOrMiddle: false),
              HebrewWord(id: 'bachuts', textNikud: 'בַּחוּץ', emoji: '🏡', targetBaseChar: 'ץ', preferRafeOrMiddle: false),
            ],
          ),
        ],
      ),
    ],
  ),
];
