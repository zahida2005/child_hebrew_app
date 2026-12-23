import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../data/hebrew_curriculum.dart';
import '../services/app_state_controller.dart';
import '../services/sound_service.dart';
import '../widgets/script_mode_switch.dart';

class FindLetterGameScreen extends StatefulWidget {
  final AppStateController appState;

  const FindLetterGameScreen({super.key, required this.appState});

  @override
  State<FindLetterGameScreen> createState() => _FindLetterGameScreenState();
}

class _FindLetterGameScreenState extends State<FindLetterGameScreen> {
  final Random _rng = Random();
  late HebrewLetter _target;
  late List<HebrewLetter> _choices;
  String? _wrongChoiceId;
  bool _solvedRound = false;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    _startNewRound(playSound: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SoundService.instance.playWhereQuestion(_target);
    });
  }

  void _startNewRound({bool playSound = true}) {
    final pool = List<HebrewLetter>.from(kHebrewLetters)..shuffle(_rng);
    final target = pool.first;
    final options = pool.take(4).toList()..shuffle(_rng);

    setState(() {
      _target = target;
      _choices = options;
      _wrongChoiceId = null;
      _solvedRound = false;
    });

    if (playSound) {
      SoundService.instance.playWhereQuestion(target);
    }
  }

  void _onPickChoice(HebrewLetter picked) {
    if (_solvedRound) return;

    if (picked.id == _target.id) {
      setState(() {
        _solvedRound = true;
        _score++;
      });
      widget.appState.markLetterStarred(_target.id);
      SoundService.instance.playPraise();
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) {
          _startNewRound(playSound: true);
        }
      });
    } else {
      setState(() => _wrongChoiceId = picked.id);
      SoundService.instance.playTryAgain();
      Future.delayed(const Duration(milliseconds: 550), () {
        if (mounted && _wrongChoiceId == picked.id) {
          setState(() => _wrongChoiceId = null);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final scriptMode = widget.appState.scriptMode;

        return Scaffold(
          backgroundColor: const Color(0xFFF1F8E9),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  // Top Bar
                  Row(
                    children: [
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        elevation: 2,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => Navigator.of(context).pop(),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.home_rounded,
                                  color: Color(0xFF2E7D32),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'חֲזָרָה',
                                  style: TextStyle(
                                    fontFamily: 'HebrewPrint',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      ScriptModeSwitch(
                        mode: scriptMode,
                        onChanged: widget.appState.setScriptMode,
                        compact: true,
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFFFFB300),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.emoji_events_rounded,
                              color: Color(0xFFFFB300),
                              size: 22,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$_score',
                              style: const TextStyle(
                                fontFamily: 'HebrewPrint',
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                                color: Color(0xFF33691E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Speaker Question Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: const Color(0xFF81C784),
                        width: 2.5,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          _solvedRound
                              ? 'כָּל הַכָּבוֹד! מְצָאתֶם אֶת הָאוֹת ${_target.nameNikud}! ⭐'
                              : 'אֵיפֹה הָאוֹת ${_target.nameNikud}?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'HebrewPrint',
                            fontWeight: FontWeight.w700,
                            fontSize: 24,
                            color: _solvedRound
                                ? const Color(0xFFE65100)
                                : const Color(0xFF1B5E20),
                          ),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: () => SoundService.instance
                              .playWhereQuestion(_target),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF26A69A),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          icon: const Icon(Icons.volume_up_rounded, size: 24),
                          label: const Text(
                            'שְׁמַע שׁוּב',
                            style: TextStyle(
                              fontFamily: 'HebrewPrint',
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Choice Cards (2x2 on phones/portrait, 4x1 row on wide landscape tablets)
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isLandscapeWide = constraints.maxWidth >= 720 &&
                            constraints.maxWidth > constraints.maxHeight;
                        return GridView.count(
                          crossAxisCount: isLandscapeWide ? 4 : 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: isLandscapeWide ? 0.92 : 1.05,
                          children: [
                            for (final option in _choices)
                              _GameChoiceTile(
                                letter: option,
                                scriptMode: scriptMode,
                                isCorrectReveal:
                                    _solvedRound && option.id == _target.id,
                                isWrongShake: _wrongChoiceId == option.id,
                                onTap: () => _onPickChoice(option),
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

class _GameChoiceTile extends StatelessWidget {
  final HebrewLetter letter;
  final ScriptMode scriptMode;
  final bool isCorrectReveal;
  final bool isWrongShake;
  final VoidCallback onTap;

  const _GameChoiceTile({
    required this.letter,
    required this.scriptMode,
    required this.isCorrectReveal,
    required this.isWrongShake,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isCorrectReveal
          ? 1.06
          : isWrongShake
              ? 0.94
              : 1.0,
      duration: const Duration(milliseconds: 180),
      child: Material(
        color: isCorrectReveal
            ? const Color(0xFFFFF8E1)
            : isWrongShake
                ? const Color(0xFFFFEBEE)
                : Colors.white,
        borderRadius: BorderRadius.circular(28),
        elevation: isCorrectReveal ? 8 : 3,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isCorrectReveal
                    ? const Color(0xFFFFB300)
                    : isWrongShake
                        ? const Color(0xFFE53935)
                        : letter.accentColor.withValues(alpha: 0.45),
                width: isCorrectReveal ? 4 : 3,
              ),
            ),
            child: Stack(
              children: [
                if (isCorrectReveal)
                  const Positioned(
                    top: 10,
                    right: 12,
                    child: Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFFB300),
                      size: 34,
                    ),
                  ),
                Center(
                  child: Text(
                    letter.letter,
                    style: TextStyle(
                      fontFamily: scriptMode.fontFamily,
                      fontWeight: FontWeight.w700,
                      fontSize: 78,
                      height: 1.05,
                      color: letter.accentColor,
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
