import 'package:material_ui/material_ui.dart';
import '../data/hebrew_curriculum.dart';
import '../services/app_state_controller.dart';
import '../services/sound_service.dart';

class SettingsScreen extends StatelessWidget {
  final AppStateController appState;

  const SettingsScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: appState.backgroundColor,
          appBar: AppBar(
            backgroundColor: const Color(0xFFFFECB3),
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              tooltip: 'חֲזָרָה',
              icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF3E2723)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.settings_rounded, color: Color(0xFFE65100)),
                SizedBox(width: 8),
                Text(
                  'הַגְדָּרוֹת',
                  style: TextStyle(
                    fontFamily: 'HebrewPrint',
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                    color: Color(0xFF3E2723),
                  ),
                ),
              ],
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                // 1. Bravo Trigger Percentage Sensitivity
                _SettingsCard(
                  icon: Icons.auto_awesome_rounded,
                  iconColor: const Color(0xFFFF8F00),
                  title: 'רְגִישׁוּת לְ״כָּל הַכָּבוֹד״ (אֲחוּז מִלּוּי הָאוֹת)',
                  trailingBadge: '${appState.bravoPercent}%',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'כַּמָּה מֵהָאוֹת הַיֶּלֶד צָרִיךְ לְמַלֵּא כְּדֵי לְקַבֵּל כּוֹכָב וְ״כָּל הַכָּבוֹד״:',
                        style: TextStyle(
                          fontFamily: 'HebrewPrint',
                          fontSize: 13.5,
                          color: Color(0xFF546E7A),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          IconButton.filledTonal(
                            onPressed: appState.bravoPercent <= 20
                                ? null
                                : () => appState.setBravoPercent(
                                      appState.bravoPercent - 5,
                                    ),
                            icon: const Icon(Icons.remove_rounded),
                          ),
                          Expanded(
                            child: Slider(
                              key: const Key('bravo_threshold_slider'),
                              value: appState.bravoPercent.toDouble(),
                              min: 20,
                              max: 95,
                              divisions: 75,
                              activeColor: const Color(0xFFFF8F00),
                              label: '${appState.bravoPercent}%',
                              onChanged: (v) =>
                                  appState.setBravoPercent(v.round()),
                            ),
                          ),
                          IconButton.filledTonal(
                            onPressed: appState.bravoPercent >= 95
                                ? null
                                : () => appState.setBravoPercent(
                                      appState.bravoPercent + 5,
                                    ),
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '20% (קַל מְאוֹד)',
                              style: TextStyle(
                                fontFamily: 'HebrewPrint',
                                fontSize: 12,
                                color: Color(0xFF78909C),
                              ),
                            ),
                            Text(
                              '95% (מִלּוּי מָלֵא)',
                              style: TextStyle(
                                fontFamily: 'HebrewPrint',
                                fontSize: 12,
                                color: Color(0xFF78909C),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // 2. Hebrew A / B Script (כתב א או כתב ב)
                _SettingsCard(
                  icon: Icons.text_fields_rounded,
                  iconColor: const Color(0xFF1E88E5),
                  title: 'סוּג כְּתָב עִבְרִי (כְּתָב א׳ אוֹ כְּתָב ב׳)',
                  child: Row(
                    children: [
                      Expanded(
                        child: _ScriptChoiceCard(
                          title: 'כְּתָב א׳',
                          subtitle: 'דְּפוּס',
                          sample: 'א ב ג',
                          fontFamily: 'HebrewPrint',
                          selected:
                              appState.scriptMode == ScriptMode.printScript,
                          onTap: () =>
                              appState.setScriptMode(ScriptMode.printScript),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ScriptChoiceCard(
                          title: 'כְּתָב ב׳',
                          subtitle: 'כְּתָב יָד',
                          sample: 'א ב ג',
                          fontFamily: 'HebrewCursive',
                          selected:
                              appState.scriptMode == ScriptMode.cursiveScript,
                          onTap: () =>
                              appState.setScriptMode(ScriptMode.cursiveScript),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // 3. Voice Selection: Woman / Man / Child (אישה / גבר / ילד)
                _SettingsCard(
                  icon: Icons.record_voice_over_rounded,
                  iconColor: const Color(0xFF00897B),
                  title: 'קוֹל הַקְרָאָה (אִשָּׁה / גֶּבֶר / יֶלֶד)',
                  child: Row(
                    children: [
                      Expanded(
                        child: _VoiceOptionButton(
                          profile: VoiceProfile.woman,
                          icon: Icons.face_3_rounded,
                          selected:
                              appState.voiceProfile == VoiceProfile.woman,
                          onTap: () =>
                              appState.setVoiceProfile(VoiceProfile.woman),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _VoiceOptionButton(
                          profile: VoiceProfile.man,
                          icon: Icons.face_6_rounded,
                          selected: appState.voiceProfile == VoiceProfile.man,
                          onTap: () =>
                              appState.setVoiceProfile(VoiceProfile.man),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _VoiceOptionButton(
                          profile: VoiceProfile.child,
                          icon: Icons.child_care_rounded,
                          selected:
                              appState.voiceProfile == VoiceProfile.child,
                          onTap: () =>
                              appState.setVoiceProfile(VoiceProfile.child),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // 4. Background Color
                _SettingsCard(
                  icon: Icons.palette_rounded,
                  iconColor: const Color(0xFF8E24AA),
                  title: 'צֶבַע רֶקַע הָאַפְּלִיקַצְיָה',
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (int i = 0; i < kBackgroundOptions.length; i++)
                        GestureDetector(
                          onTap: () => appState.setBackgroundColorIndex(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: kBackgroundOptions[i].color,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: appState.backgroundColorIndex == i
                                    ? const Color(0xFF3E2723)
                                    : const Color(0xFFCFD8DC),
                                width:
                                    appState.backgroundColorIndex == i ? 2.8 : 1.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x12000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (appState.backgroundColorIndex == i) ...[
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: Color(0xFFE65100),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  kBackgroundOptions[i].labelNikud,
                                  style: const TextStyle(
                                    fontFamily: 'HebrewPrint',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    color: Color(0xFF37474F),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // 5. Default Drawing Color
                _SettingsCard(
                  icon: Icons.brush_rounded,
                  iconColor: const Color(0xFFE53935),
                  title: 'צֶבַע צִיּוּר בְּרִירַת מֶחְדָּל',
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (int i = 0; i < kDrawingCrayonColors.length; i++)
                        GestureDetector(
                          onTap: () => appState.setDefaultDrawColorIndex(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: appState.defaultDrawColorIndex == i ? 44 : 38,
                            height:
                                appState.defaultDrawColorIndex == i ? 44 : 38,
                            decoration: BoxDecoration(
                              color: kDrawingCrayonColors[i],
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: appState.defaultDrawColorIndex == i
                                    ? const Color(0xFF212121)
                                    : Colors.white,
                                width: appState.defaultDrawColorIndex == i
                                    ? 3.5
                                    : 2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x26000000),
                                  blurRadius: 5,
                                ),
                              ],
                            ),
                            child: appState.defaultDrawColorIndex == i
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  )
                                : null,
                          ),
                        ),
                      // Rainbow Brush Option
                      GestureDetector(
                        onTap: () => appState.setDefaultDrawColorIndex(
                          kRainbowDrawColorIndex,
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: appState.defaultDrawColorIndex ==
                                  kRainbowDrawColorIndex
                              ? 46
                              : 40,
                          height: appState.defaultDrawColorIndex ==
                                  kRainbowDrawColorIndex
                              ? 46
                              : 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const SweepGradient(
                              colors: [
                                Colors.red,
                                Colors.orange,
                                Colors.yellow,
                                Colors.green,
                                Colors.blue,
                                Colors.purple,
                                Colors.red,
                              ],
                            ),
                            border: Border.all(
                              color: appState.defaultDrawColorIndex ==
                                      kRainbowDrawColorIndex
                                  ? const Color(0xFF212121)
                                  : Colors.white,
                              width: appState.defaultDrawColorIndex ==
                                      kRainbowDrawColorIndex
                                  ? 3.5
                                  : 2,
                            ),
                          ),
                          child: Icon(
                            appState.defaultDrawColorIndex ==
                                    kRainbowDrawColorIndex
                                ? Icons.check_rounded
                                : Icons.auto_fix_high_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // 6. About Section at Bottom of Settings Page
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFFFE082), width: 2),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 20,
                            color: Color(0xFFE65100),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'אוֹדוֹת הָאַפְּלִיקַצְיָה (About)',
                            style: TextStyle(
                              fontFamily: 'HebrewPrint',
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                              color: Color(0xFF3E2723),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'גַּן הָאָלֶף־בֵּית',
                        style: TextStyle(
                          fontFamily: 'HebrewPrint',
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: Color(0xFFE65100),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Owner: $kAppOwnerName',
                        style: TextStyle(
                          fontFamily: 'HebrewPrint',
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Color(0xFF263238),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFFCA28)),
                        ),
                        child: const Text(
                          'Version: $kAppVersionTag',
                          style: TextStyle(
                            fontFamily: 'HebrewPrint',
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                            color: Color(0xFF5D4037),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? trailingBadge;
  final Widget child;

  const _SettingsCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.trailingBadge,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'HebrewPrint',
                    fontWeight: FontWeight.w700,
                    fontSize: 16.5,
                    color: Color(0xFF263238),
                  ),
                ),
              ),
              if (trailingBadge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFFFB300),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    trailingBadge!,
                    style: const TextStyle(
                      fontFamily: 'HebrewPrint',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Color(0xFFE65100),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ScriptChoiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String sample;
  final String fontFamily;
  final bool selected;
  final VoidCallback onTap;

  const _ScriptChoiceCard({
    required this.title,
    required this.subtitle,
    required this.sample,
    required this.fontFamily,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE3F2FD) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? const Color(0xFF1E88E5)
                : const Color(0xFFCFD8DC),
            width: selected ? 2.8 : 1.5,
          ),
        ),
        child: Column(
          children: [
            Text(
              sample,
              style: TextStyle(
                fontFamily: fontFamily,
                fontWeight: FontWeight.w700,
                fontSize: 28,
                color: selected
                    ? const Color(0xFF1565C0)
                    : const Color(0xFF455A64),
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$title ($subtitle)',
                style: TextStyle(
                  fontFamily: 'HebrewPrint',
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  color: selected
                      ? const Color(0xFF0D47A1)
                      : const Color(0xFF546E7A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceOptionButton extends StatelessWidget {
  final VoiceProfile profile;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _VoiceOptionButton({
    required this.profile,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE0F2F1) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? const Color(0xFF00897B)
                : const Color(0xFFCFD8DC),
            width: selected ? 2.8 : 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 30,
              color: selected
                  ? const Color(0xFF00695C)
                  : const Color(0xFF607D8B),
            ),
            const SizedBox(height: 6),
            Text(
              profile.labelNikud,
              style: TextStyle(
                fontFamily: 'HebrewPrint',
                fontWeight: FontWeight.w700,
                fontSize: 15.5,
                color: selected
                    ? const Color(0xFF004D40)
                    : const Color(0xFF455A64),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
