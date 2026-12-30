import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Memutar audio per balok Iqro dari folder assets/audio.
class IqroAudio {
  /// true  -> assets/audio/iqro1/halaman-1/h1_b1_k1.mp3
  /// false -> assets/audio/iqro1/h1_b1_k1.mp3
  static const bool _folderPerHalaman = true;

  final AudioPlayer _player = AudioPlayer();

  /// Dipancarkan saat audio selesai diputar.
  Stream<void> get selesai => _player.onPlayerComplete;

  String path({
    required int jilid,
    required int halaman,
    required int baris,
    required int balok,
  }) {
    // baris negatif = baris legend yang memakai satu file halaman,
    // contoh: h17.mp3 (tanpa _b.._k..)
    final nama =
        baris < 0 ? 'h$halaman.mp3' : 'h${halaman}_b${baris}_k$balok.mp3';
    final folder = _folderPerHalaman ? 'halaman-$halaman/' : '';
    return 'audio/iqro$jilid/$folder$nama';
  }

  /// Memutar satu balok. Mengembalikan false kalau gagal (file tidak ada).
  Future<bool> putar({
    required int jilid,
    required int halaman,
    required int baris,
    required int balok,
  }) async {
    final p = path(jilid: jilid, halaman: halaman, baris: baris, balok: balok);
    debugPrint('AUDIO DIPUTAR: $p');

    try {
      await _player.stop();
      await _player.play(AssetSource(p));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> berhenti() => _player.stop();

  Future<void> dispose() => _player.dispose();
}