import 'package:material_ui/material_ui.dart';
import '../data/hebrew_curriculum.dart';
import '../services/app_state_controller.dart';
import '../services/sound_service.dart';
import '../widgets/letter_tracing_board.dart';
import '../widgets/script_mode_switch.dart';
import '../widgets/word_cards_strip.dart';
import 'settings_screen.dart';

class LetterDetailScreen extends StatefulWidget {
  final int initialIndex;
  final AppStateController appState;

  const LetterDetailScreen({
    super.key,
    required this.initialIndex,
    required this.appState,
  });

  @override
  State<LetterDetailScreen> createState() => _LetterDetailScreenState();
}

class _LetterDetailScreenState extends State<LetterDetailScreen> {
  late int _currentIndex;

  HebrewLetter get _letter => kHebrewLetters[_currentIndex];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, kHebrewLetters.length - 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SoundService.instance.playLetter(_letter);
    });
  }

  void _goToIndex(int newIndex) {
    final wrapped =
        (newIndex % kHebrewLetters.length + kHebrewLetters.length) %
        kHebrewLetters.length;
    setState(() {
      _currentIndex = wrapped;
    });
    SoundService.instance.playLetter(_letter);
  }

  void _handleTraceCompleted() {
    widget.appState.markLetterStarred(_letter.id);
    SoundService.instance.playPraise();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final letter = _letter;
        final scriptMode = widget.appState.scriptMode;
        final isStarred = widget.appState.isStarred(letter.id);

        return Scaffold(
          backgroundColor: widget.appState.backgroundColor,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Column(
                children: [
                  // Top Bar: Right-side Settings + Back Home + Letter Name Badge + Print/Cursive Switch
                  Row(
                    children: [
                      // Right-side Settings Button
                      Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        elevation: 2,
                        child: InkWell(
                          key: const Key('letter_open_settings_button'),
                          customBorder: const CircleBorder(),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    SettingsScreen(appState: widget.appState),
                              ),
                            );
                          },
                          child: const Tooltip(
                            message: 'הַגְדָּרוֹת',
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Icon(
                                Icons.settings_rounded,
                                color: Color(0xFFE65100),
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Home Button
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        elevation: 2,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => Navigator.of(context).pop(),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.home_rounded,
                                  color: Color(0xFFE65100),
                                  size: 22,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'לוּחַ',
                                  style: TextStyle(
                                    fontFamily: 'HebrewPrint',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                    color: Color(0xFF4E342E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // Tappable Letter Badge & Name (speaks on tap)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => SoundService.instance.playLetter(letter),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: letter.accentColor.withValues(alpha: 0.13),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: letter.accentColor.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  letter.letter,
                                  style: TextStyle(
                                    fontFamily: scriptMode.fontFamily,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 28,
                                    height: 1.0,
                                    color: letter.accentColor,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      letter.nameNikud,
                                      style: const TextStyle(
                                        fontFamily: 'HebrewPrint',
                                        fontWeight: FontWeight.w700,
                                        fontSize: 20,
                                        color: Color(0xFF263238),
                                      ),
                                    ),
                                  ),
                                ),
                                if (isStarred) ...[
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.star_rounded,
                                    color: Color(0xFFFFB300),
                                    size: 22,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // Compact Print / Cursive Switch
                      ScriptModeSwitch(
                        mode: scriptMode,
                        onChanged: widget.appState.setScriptMode,
                        compact: true,
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Main Studio Area (Adaptive Portrait vs Landscape/Tablet)
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 680;
                        if (isWide) {
                          return Row(
                            children: [
                              Expanded(
                                flex: 6,
                                child: LetterTracingBoard(
                                  letter: letter,
                                  scriptMode: scriptMode,
                                  bravoFillThreshold:
                                      widget.appState.bravoThreshold,
                                  defaultDrawColorIndex:
                                      widget.appState.defaultDrawColorIndex,
                                  onSpeakLetter: () =>
                                      SoundService.instance.playLetter(letter),
                                  onCompletedTrace: _handleTraceCompleted,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                flex: 5,
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _LetterSpeakerBanner(
                                      letter: letter,
                                      scriptMode: scriptMode,
                                      onSpeak: () => SoundService.instance
                                          .playLetter(letter),
                                    ),
                                    WordCardsStrip(
                                      letter: letter,
                                      scriptMode: scriptMode,
                                      onTapWord: (w) =>
                                          SoundService.instance.playWord(w),
                                      onTapSyllable: (f) =>
                                          SoundService.instance.playSyllable(f),
                                    ),
                                    _BottomNavRow(
                                      accentColor: letter.accentColor,
                                      onPrevious: () =>
                                          _goToIndex(_currentIndex - 1),
                                      onSpeak: () => SoundService.instance
                                          .playLetter(letter),
                                      onNext: () =>
                                          _goToIndex(_currentIndex + 1),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }

                        // Portrait Phone Layout: Fixed Drawing Board + Nikud & Word Cards + Nav
                        return Column(
                          children: [
                            Expanded(
                              child: LetterTracingBoard(
                                letter: letter,
                                scriptMode: scriptMode,
                                bravoFillThreshold:
                                    widget.appState.bravoThreshold,
                                defaultDrawColorIndex:
                                    widget.appState.defaultDrawColorIndex,
                                onSpeakLetter: () =>
                                    SoundService.instance.playLetter(letter),
                                onCompletedTrace: _handleTraceCompleted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            WordCardsStrip(
                              letter: letter,
                              scriptMode: scriptMode,
                              onTapWord: (w) =>
                                  SoundService.instance.playWord(w),
                              onTapSyllable: (f) =>
                                  SoundService.instance.playSyllable(f),
                            ),
                            const SizedBox(height: 10),
                            _BottomNavRow(
                              accentColor: letter.accentColor,
                              onPrevious: () => _goToIndex(_currentIndex - 1),
                              onSpeak: () =>
                                  SoundService.instance.playLetter(letter),
                              onNext: () => _goToIndex(_currentIndex + 1),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LetterSpeakerBanner extends StatelessWidget {
  final HebrewLetter letter;
  final ScriptMode scriptMode;
  final VoidCallback onSpeak;

  const _LetterSpeakerBanner({
    required this.letter,
    required this.scriptMode,
    required this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onSpeak,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: letter.accentColor.withValues(alpha: 0.35),
              width: 2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                letter.letter,
                style: TextStyle(
                  fontFamily: scriptMode.fontFamily,
                  fontWeight: FontWeight.w700,
                  fontSize: 60,
                  height: 1.0,
                  color: letter.accentColor,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    letter.nameNikud,
                    style: const TextStyle(
                      fontFamily: 'HebrewPrint',
                      fontWeight: FontWeight.w700,
                      fontSize: 24,
                      color: Color(0xFF263238),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.volume_up_rounded,
                        size: 18,
                        color: letter.accentColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'לַחֲצוּ לִשְׁמֹעַ',
                        style: TextStyle(
                          fontFamily: 'HebrewPrint',
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: letter.accentColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavRow extends StatelessWidget {
  final Color accentColor;
  final VoidCallback onPrevious;
  final VoidCallback onSpeak;
  final VoidCallback onNext;

  const _BottomNavRow({
    required this.accentColor,
    required this.onPrevious,
    required this.onSpeak,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onPrevious,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF455A64),
              side: const BorderSide(color: Color(0xFFCFD8DC), width: 2),
              padding: const EdgeInsets.symmetric(vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              backgroundColor: Colors.white,
            ),
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            label: const Text(
              'הַקּוֹדֶמֶת',
              style: TextStyle(
                fontFamily: 'HebrewPrint',
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: onSpeak,
          style: FilledButton.styleFrom(
            backgroundColor: accentColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          icon: const Icon(Icons.volume_up_rounded, size: 22),
          label: const Text(
            'הַשְׁמַע',
            style: TextStyle(
              fontFamily: 'HebrewPrint',
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onNext,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF455A64),
              side: const BorderSide(color: Color(0xFFCFD8DC), width: 2),
              padding: const EdgeInsets.symmetric(vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              backgroundColor: Colors.white,
            ),
            icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            label: const Text(
              'הַבָּאָה',
              style: TextStyle(
                fontFamily: 'HebrewPrint',
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
