import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../data/hebrew_curriculum.dart';

class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  AudioPlayer? _player;
  bool _muted = false;
  bool _disabledForTests = false;
  final Random _rng = Random();

  static const List<String> _praiseAssets = [
    'audio/phrases/praise_1.mp3',
    'audio/phrases/praise_2.mp3',
    'audio/phrases/praise_3.mp3',
    'audio/phrases/praise_4.mp3',
  ];

  bool get isMuted => _muted;

  void setMuted(bool value) {
    _muted = value;
    if (_muted) {
      stop();
    }
  }

  void disableForTesting() {
    _disabledForTests = true;
  }

  Future<void> _playAsset(String assetRelativePath) async {
    if (_muted || _disabledForTests) return;
    try {
      _player ??= AudioPlayer();
      await _player!.stop();
      await _player!.play(AssetSource(assetRelativePath));
    } catch (e) {
      debugPrint('Audio playback skipped ($assetRelativePath): $e');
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
