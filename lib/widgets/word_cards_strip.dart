import 'package:material_ui/material_ui.dart';
import '../data/hebrew_curriculum.dart';

class WordCardsStrip extends StatefulWidget {
  final HebrewLetter letter;
  final ScriptMode scriptMode;
  final ValueChanged<HebrewWord> onTapWord;

  const WordCardsStrip({
    super.key,
    required this.letter,
    required this.scriptMode,
    required this.onTapWord,
  });

  @override
  State<WordCardsStrip> createState() => _WordCardsStripState();
}

class _WordCardsStripState extends State<WordCardsStrip> {
  String? _activeWordId;

  void _handleWordTap(HebrewWord word) {
    setState(() => _activeWordId = word.id);
    widget.onTapWord(word);
    Future.delayed(const Duration(milliseconds: 550), () {
      if (mounted && _activeWordId == word.id) {
        setState(() => _activeWordId = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final headerText = widget.letter.isFinal
        ? 'מִלִּים שֶׁמִּסְתַּיְּמוֹת בְּ־${widget.letter.letter}׳  (${widget.letter.regularPair} ← ${widget.letter.letter}):'
        : 'מִלִּים שֶׁמַּתְחִילוֹת בָּאוֹת ${widget.letter.letter}׳:';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 4, bottom: 6),
          child: Row(
            children: [
              Icon(
                Icons.auto_stories_rounded,
                size: 18,
                color: widget.letter.accentColor,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  headerText,
                  style: const TextStyle(
                    fontFamily: 'HebrewPrint',
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: Color(0xFF37474F),
                  ),
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            for (int i = 0; i < widget.letter.words.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _WordCard(
                  word: widget.letter.words[i],
                  accentColor: widget.letter.accentColor,
                  highlightLast: widget.letter.isFinal,
                  scriptMode: widget.scriptMode,
                  isBouncing: _activeWordId == widget.letter.words[i].id,
                  onTap: () => _handleWordTap(widget.letter.words[i]),
                ),
              ),
            ],
          ],
        ),
      ],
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
      scale: isBouncing ? 1.07 : 1.0,
      duration: const Duration(milliseconds: 180),
      curve: Curves.elasticOut,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        elevation: isBouncing ? 6 : 2,
        shadowColor: accentColor.withValues(alpha: 0.3),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isBouncing
                    ? accentColor
                    : accentColor.withValues(alpha: 0.30),
                width: isBouncing ? 2.5 : 1.8,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        word.emoji,
                        style: const TextStyle(fontSize: 30, height: 1.1),
                      ),
                    ),
                    Positioned(
                      top: -2,
                      left: -6,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.volume_up_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                FittedBox(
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
                        if (parts.after.isNotEmpty) TextSpan(text: parts.after),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
