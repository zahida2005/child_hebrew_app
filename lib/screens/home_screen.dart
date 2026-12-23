import 'package:material_ui/material_ui.dart';
import '../data/hebrew_curriculum.dart';
import '../services/app_state_controller.dart';
import 'find_letter_game_screen.dart';
import 'letter_detail_screen.dart';
import 'settings_screen.dart';
import '../widgets/script_mode_switch.dart';

class HomeScreen extends StatelessWidget {
  final AppStateController appState;

  const HomeScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final regularLetters =
            kHebrewLetters.where((l) => !l.isFinal).toList();
        final finalLetters =
            kHebrewLetters.where((l) => l.isFinal).toList();

        return Scaffold(
          backgroundColor: appState.backgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                // Sunny Top Header
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFFECB3), Color(0xFFFFF8E1)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          // Right-side Settings button (first item in RTL Row = rightmost side)
                          Material(
                            color: Colors.white,
                            shape: const CircleBorder(),
                            elevation: 2,
                            child: InkWell(
                              key: const Key('open_settings_button'),
                              customBorder: const CircleBorder(),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        SettingsScreen(appState: appState),
                                  ),
                                );
                              },
                              child: const Tooltip(
                                message: 'הַגְדָּרוֹת',
                                child: Padding(
                                  padding: EdgeInsets.all(9.0),
                                  child: Icon(
                                    Icons.settings_rounded,
                                    color: Color(0xFFE65100),
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFB300),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              'אב',
                              style: TextStyle(
                                fontFamily: 'HebrewPrint',
                                fontWeight: FontWeight.w700,
                                fontSize: 20,
                                color: Colors.white,
                                height: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'גַּן הָאָלֶף־בֵּית',
                                  style: TextStyle(
                                    fontFamily: 'HebrewPrint',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 23,
                                    color: Color(0xFF3E2723),
                                  ),
                                ),
                                Text(
                                  'בַּחֲרוּ אוֹת לִשְׁמֹעַ וְלִכְתֹּב!',
                                  style: TextStyle(
                                    fontFamily: 'HebrewPrint',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13,
                                    color: Color(0xFF6D4C41),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Stars Counter Pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFFFCA28),
                                width: 2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Color(0xFFFFB300),
                                  size: 22,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${appState.starsCount}/${kHebrewLetters.length}',
                                  style: const TextStyle(
                                    fontFamily: 'HebrewPrint',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: Color(0xFF4E342E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Mute/Unmute button
                          Material(
                            color: Colors.white,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: appState.toggleMuted,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(
                                  appState.isMuted
                                      ? Icons.volume_off_rounded
                                      : Icons.volume_up_rounded,
                                  color: appState.isMuted
                                      ? const Color(0xFF9E9E9E)
                                      : const Color(0xFFE65100),
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Print/Cursive Switch + Listening Mini-Game Button
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ScriptModeSwitch(
                            mode: appState.scriptMode,
                            onChanged: appState.setScriptMode,
                          ),
                          FilledButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => FindLetterGameScreen(
                                    appState: appState,
                                  ),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF26A69A),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              elevation: 2,
                            ),
                            icon: const Icon(Icons.extension_rounded, size: 20),
                            label: const Text(
                              'מִשְׂחָק: אֵיפֹה הָאוֹת?',
                              style: TextStyle(
                                fontFamily: 'HebrewPrint',
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Scrollable Grid of 22 Regular Letters + 5 Final Letters
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth >= 840
                          ? 6
                          : constraints.maxWidth >= 560
                              ? 5
                              : 3;

                      return CustomScrollView(
                        slivers: [
                          const SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(18, 14, 18, 10),
                              child: Text(
                                'הָאוֹתִיּוֹת א׳–ת׳',
                                style: TextStyle(
                                  fontFamily: 'HebrewPrint',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                  color: Color(0xFF4E342E),
                                ),
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            sliver: SliverGrid(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 0.92,
                                  ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final item = regularLetters[index];
                                  return _LetterGridTile(
                                    letter: item,
                                    scriptMode: appState.scriptMode,
                                    isStarred: appState.isStarred(item.id),
                                    onTap: () => _openLetter(context, item),
                                  );
                                },
                                childCount: regularLetters.length,
                              ),
                            ),
                          ),

                          // Section Header for 5 Final Letters
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEDE7F6),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: const Color(0xFFB39DDB),
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.auto_awesome_rounded,
                                      color: Color(0xFF5E35B1),
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'אוֹתִיּוֹת סוֹפִיּוֹת  (ך, ם, ן, ף, ץ)',
                                      style: TextStyle(
                                        fontFamily: 'HebrewPrint',
                                        fontWeight: FontWeight.w700,
                                        fontSize: 17,
                                        color: Color(0xFF4527A0),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                            sliver: SliverGrid(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 0.92,
                                  ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final item = finalLetters[index];
                                  return _LetterGridTile(
                                    letter: item,
                                    scriptMode: appState.scriptMode,
                                    isStarred: appState.isStarred(item.id),
                                    onTap: () => _openLetter(context, item),
                                  );
                                },
                                childCount: finalLetters.length,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openLetter(BuildContext context, HebrewLetter item) {
    final idx = kHebrewLetters.indexWhere((e) => e.id == item.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LetterDetailScreen(
          initialIndex: idx < 0 ? 0 : idx,
          appState: appState,
        ),
      ),
    );
  }
}

class _LetterGridTile extends StatelessWidget {
  final HebrewLetter letter;
  final ScriptMode scriptMode;
  final bool isStarred;
  final VoidCallback onTap;

  const _LetterGridTile({
    required this.letter,
    required this.scriptMode,
    required this.isStarred,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      elevation: 3,
      shadowColor: letter.accentColor.withValues(alpha: 0.25),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: letter.accentColor.withValues(alpha: 0.45),
              width: 2.5,
            ),
            gradient: LinearGradient(
              colors: [
                Colors.white,
                letter.accentColor.withValues(alpha: 0.09),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          padding: const EdgeInsets.all(8),
          child: Stack(
            children: [
              // Word emoji preview badge (top-left)
              Positioned(
                top: 0,
                left: 2,
                child: Text(
                  letter.words.first.emoji,
                  style: const TextStyle(fontSize: 18),
                ),
              ),

              // Earned Gold Star (top-right)
              if (isStarred)
                const Positioned(
                  top: -2,
                  right: 0,
                  child: Icon(
                    Icons.star_rounded,
                    color: Color(0xFFFFB300),
                    size: 24,
                  ),
                )
              else if (letter.isFinal && letter.regularPair != null)
                Positioned(
                  top: 2,
                  right: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: letter.accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${letter.regularPair}←',
                      style: TextStyle(
                        fontFamily: 'HebrewPrint',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: letter.accentColor,
                      ),
                    ),
                  ),
                ),

              // Center Big Letter & Name
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          letter.letter,
                          style: TextStyle(
                            fontFamily: scriptMode.fontFamily,
                            fontWeight: FontWeight.w700,
                            fontSize: 46,
                            height: 1.05,
                            color: letter.accentColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          letter.nameNikud,
                          style: const TextStyle(
                            fontFamily: 'HebrewPrint',
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Color(0xFF37474F),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
