import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/hebrew_curriculum.dart';
import 'sound_service.dart';

const String kAppOwnerName = 'Zahi David';
const String kAppVersionTag = '1.0.2';

class BackgroundColorOption {
  final String labelNikud;
  final Color color;

  const BackgroundColorOption({
    required this.labelNikud,
    required this.color,
  });
}

const List<BackgroundColorOption> kBackgroundOptions = [
  BackgroundColorOption(labelNikud: 'קְרֵם חַם', color: Color(0xFFFFFBF0)),
  BackgroundColorOption(labelNikud: 'שָׁמַיִם', color: Color(0xFFEBF5FF)),
  BackgroundColorOption(labelNikud: 'מֶנְתָּה', color: Color(0xFFEDF8F0)),
  BackgroundColorOption(labelNikud: 'וְרַדְרַד', color: Color(0xFFFFF0F5)),
  BackgroundColorOption(labelNikud: 'לָוֶנְדֶּר', color: Color(0xFFF4EEFF)),
  BackgroundColorOption(labelNikud: 'לָבָן נָקִי', color: Color(0xFFFFFFFF)),
];

const List<Color> kDrawingCrayonColors = [
  Color(0xFFE53935), // Red
  Color(0xFFFB8C00), // Orange
  Color(0xFF43A047), // Green
  Color(0xFF1E88E5), // Blue (default index 3)
  Color(0xFF8E24AA), // Purple
  Color(0xFFD81B60), // Pink
  Color(0xFF263238), // Dark Charcoal
];

const int kRainbowDrawColorIndex = -1;

class AppStateController extends ChangeNotifier {
  static const String _kStarsKey = 'starred_letters_v1';
  static const String _kScriptKey = 'script_mode_v1';
  static const String _kMutedKey = 'sound_muted_v1';
  static const String _kBravoPercentKey = 'bravo_percent_v1';
  static const String _kBgColorIndexKey = 'bg_color_index_v1';
  static const String _kDrawColorIndexKey = 'draw_color_index_v1';
  static const String _kVoiceProfileKey = 'voice_profile_v1';

  final Set<String> _starredIds = <String>{};
  ScriptMode _scriptMode = ScriptMode.printScript;
  bool _isMuted = false;
  int _bravoPercent = 85; // 20..95
  int _backgroundColorIndex = 0;
  int _defaultDrawColorIndex = 3; // Sky Blue default (-1 = Rainbow)
  VoiceProfile _voiceProfile = VoiceProfile.woman;

  Set<String> get starredIds => Set.unmodifiable(_starredIds);
  int get starsCount => _starredIds.length;
  ScriptMode get scriptMode => _scriptMode;
  bool get isMuted => _isMuted;

  int get bravoPercent => _bravoPercent;
  double get bravoThreshold => (_bravoPercent / 100.0).clamp(0.20, 0.95);

  int get backgroundColorIndex => _backgroundColorIndex;
  Color get backgroundColor =>
      kBackgroundOptions[_backgroundColorIndex.clamp(
        0,
        kBackgroundOptions.length - 1,
      )]
          .color;

  int get defaultDrawColorIndex => _defaultDrawColorIndex;
  VoiceProfile get voiceProfile => _voiceProfile;

  bool isStarred(String letterId) => _starredIds.contains(letterId);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedStars = prefs.getStringList(_kStarsKey) ?? const <String>[];
      _starredIds
        ..clear()
        ..addAll(savedStars);

      final savedScript = prefs.getString(_kScriptKey);
      _scriptMode = savedScript == 'cursive'
          ? ScriptMode.cursiveScript
          : ScriptMode.printScript;

      _isMuted = prefs.getBool(_kMutedKey) ?? false;
      _bravoPercent = (prefs.getInt(_kBravoPercentKey) ?? 85).clamp(20, 95);
      _backgroundColorIndex = (prefs.getInt(_kBgColorIndexKey) ?? 0).clamp(
        0,
        kBackgroundOptions.length - 1,
      );
      _defaultDrawColorIndex = (prefs.getInt(_kDrawColorIndexKey) ?? 3).clamp(
        kRainbowDrawColorIndex,
        kDrawingCrayonColors.length - 1,
      );
      _voiceProfile =
          VoiceProfileX.fromKey(prefs.getString(_kVoiceProfileKey));

      SoundService.instance.setMuted(_isMuted);
      SoundService.instance.setVoiceProfile(_voiceProfile);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setScriptMode(ScriptMode mode) async {
    if (_scriptMode == mode) return;
    _scriptMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kScriptKey,
        mode == ScriptMode.cursiveScript ? 'cursive' : 'print',
      );
    } catch (_) {}
  }

  Future<void> toggleMuted() async {
    _isMuted = !_isMuted;
    SoundService.instance.setMuted(_isMuted);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kMutedKey, _isMuted);
    } catch (_) {}
  }

  Future<void> setBravoPercent(int percent) async {
    final clamped = percent.clamp(20, 95);
    if (_bravoPercent == clamped) return;
    _bravoPercent = clamped;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kBravoPercentKey, _bravoPercent);
    } catch (_) {}
  }

  Future<void> setBackgroundColorIndex(int index) async {
    final clamped = index.clamp(0, kBackgroundOptions.length - 1);
    if (_backgroundColorIndex == clamped) return;
    _backgroundColorIndex = clamped;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kBgColorIndexKey, _backgroundColorIndex);
    } catch (_) {}
  }

  Future<void> setDefaultDrawColorIndex(int index) async {
    final clamped = index.clamp(
      kRainbowDrawColorIndex,
      kDrawingCrayonColors.length - 1,
    );
    if (_defaultDrawColorIndex == clamped) return;
    _defaultDrawColorIndex = clamped;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kDrawColorIndexKey, _defaultDrawColorIndex);
    } catch (_) {}
  }

  Future<void> setVoiceProfile(VoiceProfile profile) async {
    if (_voiceProfile == profile) {
      SoundService.instance.playPraise();
      return;
    }
    _voiceProfile = profile;
    SoundService.instance.setVoiceProfile(profile);
    notifyListeners();
    SoundService.instance.playPraise();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kVoiceProfileKey, profile.key);
    } catch (_) {}
  }

  Future<void> markLetterStarred(String letterId) async {
    if (_starredIds.add(letterId)) {
      notifyListeners();
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(_kStarsKey, _starredIds.toList());
      } catch (_) {}
    }
  }
}
