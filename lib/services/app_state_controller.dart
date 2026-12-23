import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/hebrew_curriculum.dart';
import 'sound_service.dart';

class AppStateController extends ChangeNotifier {
  static const String _kStarsKey = 'starred_letters_v1';
  static const String _kScriptKey = 'script_mode_v1';
  static const String _kMutedKey = 'sound_muted_v1';

  final Set<String> _starredIds = <String>{};
  ScriptMode _scriptMode = ScriptMode.printScript;
  bool _isMuted = false;

  Set<String> get starredIds => Set.unmodifiable(_starredIds);
  int get starsCount => _starredIds.length;
  ScriptMode get scriptMode => _scriptMode;
  bool get isMuted => _isMuted;

  bool isStarred(String letterId) => _starredIds.contains(letterId);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedStars = prefs.getStringList(_kStarsKey) ?? const <String>[];
      _starredIds
        ..clear()
        ..addAll(savedStars);

      final savedScript = prefs.getString(_kScriptKey);
      if (savedScript == 'cursive') {
        _scriptMode = ScriptMode.cursiveScript;
      } else {
        _scriptMode = ScriptMode.printScript;
      }

      _isMuted = prefs.getBool(_kMutedKey) ?? false;
      SoundService.instance.setMuted(_isMuted);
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
