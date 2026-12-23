import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../data/hebrew_curriculum.dart';

enum VoiceProfile {
  woman, // אִשָּׁה
  man, // גֶּבֶר
  child, // יֶלֶד
}

extension VoiceProfileX on VoiceProfile {
  String get key => switch (this) {
        VoiceProfile.woman => 'woman',
        VoiceProfile.man => 'man',
        VoiceProfile.child => 'child',
      };

  String get labelNikud => switch (this) {
        VoiceProfile.woman => 'אִשָּׁה',
        VoiceProfile.man => 'גֶּבֶר',
        VoiceProfile.child => 'יֶלֶד',
      };

  String get assetFolder => switch (this) {
        VoiceProfile.woman => 'audio',
        VoiceProfile.man => 'audio_man',
        VoiceProfile.child => 'audio_child',
      };

  static VoiceProfile fromKey(String? key) => switch (key) {
        'man' => VoiceProfile.man,
        'child' => VoiceProfile.child,
        _ => VoiceProfile.woman,
      };
}

class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  AudioPlayer? _player;
  bool _muted = false;
  bool _disabledForTests = false;
  VoiceProfile _voiceProfile = VoiceProfile.woman;
  final Random _rng = Random();

  static const List<String> _praiseAssets = [
    'audio/phrases/praise_1.mp3',
    'audio/phrases/praise_2.mp3',
    'audio/phrases/praise_3.mp3',
    'audio/phrases/praise_4.mp3',
  ];

  bool get isMuted => _muted;
  VoiceProfile get voiceProfile => _voiceProfile;

  void setMuted(bool value) {
    _muted = value;
    if (_muted) {
      stop();
    }
  }

  void setVoiceProfile(VoiceProfile profile) {
    _voiceProfile = profile;
  }

  void disableForTesting() {
    _disabledForTests = true;
  }

  String resolveAssetForVoice(
    String canonicalAssetPath, [
    VoiceProfile? overrideProfile,
  ]) {
    final profile = overrideProfile ?? _voiceProfile;
    if (profile == VoiceProfile.woman) return canonicalAssetPath;
    if (canonicalAssetPath.startsWith('audio/')) {
      return '${profile.assetFolder}/${canonicalAssetPath.substring('audio/'.length)}';
    }
    return canonicalAssetPath;
  }

  Future<void> _playAsset(String assetRelativePath) async {
    if (_muted || _disabledForTests) return;
    final localizedPath = resolveAssetForVoice(assetRelativePath);
    try {
      _player ??= AudioPlayer();
      await _player!.stop();
      await _player!.play(AssetSource(localizedPath));
    } catch (e) {
      debugPrint('Audio playback skipped ($localizedPath): $e');
    }
  }

  Future<void> playLetter(HebrewLetter letter) =>
      _playAsset(letter.letterAudioAsset);

  Future<void> playSyllable(NikudForm form) =>
      _playAsset(form.syllableAudioAsset);

  Future<void> playWord(HebrewWord word) => _playAsset(word.audioAsset);

  Future<void> playWhereQuestion(HebrewLetter letter) =>
      _playAsset(letter.whereAudioAsset);

  Future<void> playPraise() {
    final asset = _praiseAssets[_rng.nextInt(_praiseAssets.length)];
    return _playAsset(asset);
  }

  Future<void> playTryAgain() => _playAsset('audio/phrases/try_again.mp3');

  Future<void> stop() async {
    if (_disabledForTests) return;
    try {
      await _player?.stop();
    } catch (_) {}
  }
}
