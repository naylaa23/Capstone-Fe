import 'package:flutter/material.dart';

import 'waktu_kuis_sheet.dart';

/// Timer + bar timer + sheet "Waktu habis!" yang bisa dipakai semua level.
///
/// Cara pakai di state level:
///   class _KuisLevelXScreenState extends State<KuisLevelXScreen>
///       with SingleTickerProviderStateMixin, KuisWaktuMixin { ... }
mixin KuisWaktuMixin<T extends StatefulWidget> on State<T>, TickerProvider {
  /// Batas waktu level ini (detik). Override di tiap level.
  int get batasDetik => 30;

  /// Cara baca latin untuk sheet "Waktu habis!". null = tidak ditampilkan.
  String? get bacaanWaktuHabis => null;

  /// true kalau anak sudah menjawab benar (timer tidak boleh habis lagi).
  bool get sudahSelesai;

  /// Dipanggil saat waktu habis, sebelum sheet tampil.
  /// Isi dengan setState(() => _salah++) dan sejenisnya.
  void saatWaktuHabis() {}

  late final AnimationController waktu = AnimationController(
    vsync: this,
    duration: Duration(seconds: batasDetik),
  );

  /// Panggil di initState() setelah super.initState().
  void mulaiWaktu() {
    waktu.addStatusListener((status) {
      if (status == AnimationStatus.completed) _waktuHabis();
    });
    waktu.forward();
  }

  /// Panggil saat jawaban benar.
  void hentikanWaktu() => waktu.stop();

  Future<void> _waktuHabis() async {
    if (!mounted || sudahSelesai) return;
    saatWaktuHabis();

    final aksi = await tampilkanWaktuKuisSheet(
      context,
      bacaan: bacaanWaktuHabis,
    );
    if (!mounted) return;

    if (aksi == WaktuKuisAksi.kembaliKeLevel) {
      Navigator.pop(context);
    } else {
      waktu.forward(from: 0); // "Coba lagi" atau sheet ditutup
    }
  }

  /// Bar timer: ikon jam, sisa waktu (mm:ss), bar oranye yang menyusut.
  Widget barWaktu() {
    const navy = Color(0xFF2A1B6B);
    const orange = Color(0xFFF77F1E);
    const pinkSoft = Color(0xFFFCD6E6);

    return AnimatedBuilder(
      animation: waktu,
      builder: (_, __) {
        var sisa = (batasDetik * (1 - waktu.value)).ceil();
        if (sisa < 0) sisa = 0;
        if (sisa > batasDetik) sisa = batasDetik;
        final menit = sisa ~/ 60;
        final detik = (sisa % 60).toString().padLeft(2, '0');

        return Row(
          children: [
            const Icon(Icons.timer_outlined, size: 14, color: navy),
            const SizedBox(width: 4),
            Text(
              '$menit:$detik',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: navy,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: 1 - waktu.value,
                  minHeight: 8,
                  backgroundColor: pinkSoft,
                  valueColor: const AlwaysStoppedAnimation<Color>(orange),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}