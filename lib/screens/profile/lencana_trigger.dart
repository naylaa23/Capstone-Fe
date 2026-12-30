import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'lencana_baru_screen.dart';

/// Menampilkan layar "Lencana Baru!" hanya sekali untuk tiap lencana.
class LencanaTrigger {
  LencanaTrigger._();

  /// [kunci] unik per lencana, contoh: 'iqro1_lancar'.
  /// Mengembalikan true kalau anak menekan tombol "Lanjut ...".
  static Future<bool> bukaSekali({
    required BuildContext context,
    required String kunci,
    String? judul,
    String? keterangan,
    IconData? ikon,
    String? teksTombol,
    VoidCallback? onLanjut,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'lencana_sudah_tampil_$kunci';
    if (prefs.getBool(key) ?? false) return false;

    // Tandai dulu supaya tidak muncul dua kali
    await prefs.setBool(key, true);
    if (!context.mounted) return false;

    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => LencanaBaruScreen(
          judul: judul ?? 'Lancar Membaca Iqro 1',
          keterangan: keterangan ??
              'Kamu sudah menyelesaikan Iqro 1. Lanjut ke Iqro 2 ya!',
          ikon: ikon ?? Icons.menu_book_rounded,
          teksTombol: teksTombol ?? 'Lanjut belajar Iqro 2',
          onLanjut: onLanjut,
        ),
      ),
    );
    return hasil == true;
  }
}