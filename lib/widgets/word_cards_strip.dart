import 'package:material_ui/material_ui.dart';
import '../data/hebrew_curriculum.dart';

class WordCardsStrip extends StatefulWidget {
  final HebrewLetter letter;
  final ScriptMode scriptMode;
  final ValueChanged<HebrewWord> onTapWord;
  final ValueChanged<NikudForm> onTapSyllable;

  const WordCardsStrip({
    super.key,
    required this.letter,
    required this.scriptMode,
    required this.onTapWord,
    required this.onTapSyllable,
  });

  @override
  State<WordCardsStrip> createState() => _WordCardsStripState();
}

class _WordCardsStripState extends State<WordCardsStrip> {
  int _variantIndex = 0;
  int _formIndex = 0;
  String? _activeWordId;

  @override
  void didUpdateWidget(covariant WordCardsStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.letter.id != widget.letter.id) {
      setState(() {
        _variantIndex = 0;
        _formIndex = 0;
        _activeWordId = null;
      });
    }
  }

  PronunciationVariant get _currentVariant =>
      widget.letter.variants[_variantIndex.clamp(
        0,
        widget.letter.variants.length - 1,
      )];

  NikudForm get _currentForm => _currentVariant.forms[_formIndex.clamp(
        0,
        _currentVariant.forms.length - 1,
      )];

  void _selectVariant(int index) {
    if (index == _variantIndex) return;
    setState(() {
      _variantIndex = index;
      _formIndex = 0;
    });
    widget.onTapSyllable(_currentForm);
  }

  void _selectForm(int index) {
    setState(() {
      _formIndex = index;
    });
    widget.onTapSyllable(_currentForm);
  }

  void _handleWordTap(HebrewWord word) {
    setState(() => _activeWordId = word.id);
    widget.onTapWord(word);
    Future.delayed(const Duration(milliseconds: 550), () {
      if (mounted && _activeWordId == word.id) {
        setState(() => _activeWordId = null);
      }
    });
  }

  void _openAllNikudSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFFBF2),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.80,
            minChildSize: 0.50,
            maxChildSize: 0.94,
            builder: (ctx, scrollController) {
              return _AllNikudWordsSheet(
                letter: widget.letter,
                scriptMode: widget.scriptMode,
                scrollController: scrollController,
                onTapWord: widget.onTapWord,
                onTapSyllable: widget.onTapSyllable,
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final variants = widget.letter.variants;
    final currentVariant = _currentVariant;
    final currentForm = _currentForm;
    final accent = widget.letter.accentColor;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: accent.withValues(alpha: 0.28),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top row: Variant switch (for בּ/ב, כּ/כ, פּ/פ, שׁ/שׂ) OR title + "כל הניקוד" gallery button
          Row(
            children: [
              if (variants.length > 1)
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (int i = 0; i < variants.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: GestureDetector(
                              onTap: () => _selectVariant(i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _variantIndex == i
                                      ? accent
                                      : accent.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  variants[i].label,
                                  style: TextStyle(
                                    fontFamily: 'HebrewPrint',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                    color: _variantIndex == i
                                        ? Colors.white
                                        : accent,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.record_voice_over_rounded, size: 17, color: accent),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'נִיקּוּד וַהֲגִיָּה — ${currentForm.nikudName}:',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'HebrewPrint',
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Color(0xFF37474F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(width: 6),

              // Open full gallery of all Nikud forms & words for this letter
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _openAllNikudSheet(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFFCA28)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.grid_view_rounded,
                        size: 15,
                        color: Color(0xFFE65100),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'כָּל הַנִּיקּוּד',
                        style: TextStyle(
                          fontFamily: 'HebrewPrint',
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: Color(0xFFE65100),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 7),

          // Interactive Horizontal Nikud Syllable Selector Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < currentVariant.forms.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: _NikudChip(
                      form: currentVariant.forms[i],
                      scriptMode: widget.scriptMode,
                      accentColor: accent,
                      selected: _formIndex == i,
                      onTap: () => _selectForm(i),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Illustrated Word Cards for the Active Nikud Form
          Row(
            children: [
              for (int i = 0; i < currentForm.words.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _WordCard(
                    word: currentForm.words[i],
                    accentColor: accent,
                    highlightLast: widget.letter.isFinal,
                    scriptMode: widget.scriptMode,
                    isBouncing: _activeWordId == currentForm.words[i].id,
                    onTap: () => _handleWordTap(currentForm.words[i]),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _NikudChip extends StatelessWidget {
  final NikudForm form;
  final ScriptMode scriptMode;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;

  const _NikudChip({
    required this.form,
    required this.scriptMode,
    required this.accentColor,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Show first compact symbol token on chip (e.g. "בָּ" from "בָּ / בַּ")
    final shortSymbol = form.symbol.split(' / ').first;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? accentColor : accentColor.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? accentColor : accentColor.withValues(alpha: 0.32),
            width: selected ? 2 : 1.3,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  shortSymbol,
                  style: TextStyle(
                    fontFamily: scriptMode.fontFamily,
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    height: 1.1,
                    color: selected ? Colors.white : const Color(0xFF263238),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.volume_up_rounded,
                  size: 13,
                  color: selected
                      ? Colors.white.withValues(alpha: 0.9)
                      : accentColor,
                ),
              ],
            ),
            Text(
              form.nikudName,
              style: TextStyle(
                fontFamily: 'HebrewPrint',
                fontWeight: FontWeight.w500,
                fontSize: 10.5,
                color: selected
                    ? Colors.white.withValues(alpha: 0.95)
                    : const Color(0xFF546E7A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WordCard extends StatelessWidget {
  final HebrewWord word;
  final Color accentColor;
  final bool highlightLast;
  final ScriptMode scriptMode;
  final bool isBouncing;
  final VoidCallback onTap;

  const _WordCard({
    required this.word,
    required this.accentColor,
    required this.highlightLast,
    required this.scriptMode,
    required this.isBouncing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final parts = word.splitForHighlight(highlightLast: highlightLast);
    final fontFamily = scriptMode.fontFamily;

    return AnimatedScale(
      scale: isBouncing ? 1.06 : 1.0,
      duration: const Duration(milliseconds: 180),
      curve: Curves.elasticOut,
      child: Material(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(18),
        elevation: isBouncing ? 5 : 1,
        shadowColor: accentColor.withValues(alpha: 0.25),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isBouncing
                    ? accentColor
                    : accentColor.withValues(alpha: 0.28),
                width: isBouncing ? 2.3 : 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    word.emoji,
                    style: const TextStyle(fontSize: 23, height: 1.1),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: RichText(
                      textDirection: TextDirection.rtl,
                      text: TextSpan(
                        style: TextStyle(
                          fontFamily: fontFamily,
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          color: const Color(0xFF263238),
                        ),
                        children: [
                          if (parts.before.isNotEmpty)
                            TextSpan(text: parts.before),
                          TextSpan(
                            text: parts.highlighted,
                            style: TextStyle(
                              color: accentColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (parts.after.isNotEmpty)
                            TextSpan(text: parts.after),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.volume_up_rounded,
                  size: 16,
                  color: accentColor.withValues(alpha: 0.8),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AllNikudWordsSheet extends StatelessWidget {
  final HebrewLetter letter;
  final ScriptMode scriptMode;
  final ScrollController scrollController;
  final ValueChanged<HebrewWord> onTapWord;
  final ValueChanged<NikudForm> onTapSyllable;

  const _AllNikudWordsSheet({
    required this.letter,
    required this.scriptMode,
    required this.scrollController,
    required this.onTapWord,
    required this.onTapSyllable,
  });

  @override
  Widget build(BuildContext context) {
    final accent = letter.accentColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFFBDBDBD),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  letter.letter,
                  style: TextStyle(
                    fontFamily: scriptMode.fontFamily,
                    fontWeight: FontWeight.w700,
                    fontSize: 26,
                    color: accent,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'כָּל צוּרוֹת הַנִּיקּוּד וְהַהֲגִיָּה — ${letter.nameNikud}',
                  style: const TextStyle(
                    fontFamily: 'HebrewPrint',
                    fontWeight: FontWeight.w700,
                    fontSize: 19,
                    color: Color(0xFF263238),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: ListView(
              controller: scrollController,
              children: [
                for (final variant in letter.variants) ...[
                  if (letter.variants.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          variant.label,
                          style: TextStyle(
                            fontFamily: 'HebrewPrint',
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                            color: accent,
                          ),
                        ),
                      ),
                    ),
                  for (final form in variant.forms)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => onTapSyllable(form),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          form.symbol,
                                          style: TextStyle(
                                            fontFamily: scriptMode.fontFamily,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 20,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Icon(
                                          Icons.volume_up_rounded,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    form.nikudName,
                                    style: const TextStyle(
                                      fontFamily: 'HebrewPrint',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: Color(0xFF455A64),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              for (int i = 0; i < form.words.length; i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                Expanded(
                                  child: _WordCard(
                                    word: form.words[i],
                                    accentColor: accent,
                                    highlightLast: letter.isFinal,
                                    scriptMode: scriptMode,
                                    isBouncing: false,
                                    onTap: () => onTapWord(form.words[i]),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
