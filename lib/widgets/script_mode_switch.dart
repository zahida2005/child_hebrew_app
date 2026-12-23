import 'package:material_ui/material_ui.dart';
import '../data/hebrew_curriculum.dart';

class ScriptModeSwitch extends StatelessWidget {
  final ScriptMode mode;
  final ValueChanged<ScriptMode> onChanged;
  final bool compact;

  const ScriptModeSwitch({
    super.key,
    required this.mode,
    required this.onChanged,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFFFD54F), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildOption(
            target: ScriptMode.printScript,
            label: 'דְּפוּס',
            sample: 'א',
            fontFamily: 'HebrewPrint',
          ),
          const SizedBox(width: 4),
          _buildOption(
            target: ScriptMode.cursiveScript,
            label: 'כְּתָב',
            sample: 'א',
            fontFamily: 'HebrewCursive',
          ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required ScriptMode target,
    required String label,
    required String sample,
    required String fontFamily,
  }) {
    final bool selected = mode == target;
    return GestureDetector(
      onTap: () => onChanged(target),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 14,
          vertical: compact ? 5 : 7,
        ),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFB300) : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: compact ? 22 : 26,
              height: compact ? 22 : 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white
                    : const Color(0xFFFFF3E0),
                shape: BoxShape.circle,
              ),
              child: Text(
                sample,
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontWeight: FontWeight.w700,
                  fontSize: compact ? 14 : 16,
                  height: 1.0,
                  color: selected
                      ? const Color(0xFFE65100)
                      : const Color(0xFF5D4037),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'HebrewPrint',
                fontWeight: FontWeight.w700,
                fontSize: compact ? 14 : 16,
                color: selected ? Colors.white : const Color(0xFF5D4037),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
