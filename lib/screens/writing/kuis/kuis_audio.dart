import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Memutar audio soal kuis: assets/audio/kuis/level{N}.mp3
/// Tidak semua level punya audio. Kalau file tidak ada, putar() mengembalikan false.
class KuisAudio {
  final AudioPlayer _player = AudioPlayer();

  Stream<void> get selesai => _player.onPlayerComplete;

  String path(int level) => 'audio/kuis/level$level.mp3';

  Future<bool> putar(int level) async {
    final p = path(level);
    debugPrint('AUDIO KUIS: $p');
    try {
      await _player.stop();
      await _player.play(AssetSource(p));
      return true;
    } catch (e) {
      debugPrint('AUDIO KUIS GAGAL: $e');
      return false;
    }
  }

  Future<void> berhenti() => _player.stop();

  Future<void> dispose() => _player.dispose();
}