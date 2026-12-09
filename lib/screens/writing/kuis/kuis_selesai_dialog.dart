import 'package:flutter/material.dart';

/// Pilihan anak di dialog "Kuis selesai!".
enum KuisSelesaiAksi { mainLagi, kembaliKePeta }

/// Menampilkan dialog "Kuis selesai!".
///
/// [benar]          jumlah level yang dijawab benar, mis. 8.
/// [totalLevel]     jumlah level, mis. 10.
/// [bintang]        bintang yang terisi di baris bintang (0..[maksBintang]).
/// [bintangBaru]    bintang yang baru didapat, mis. 10 (tampil "+10 bintang").
/// [totalBintang]   total bintang anak setelah ini, mis. 22.
/// [maksBintang]    jumlah ikon bintang di baris (default 5).
///
/// Dialog tidak bisa ditutup dengan mengetuk di luar, jadi anak harus memilih
/// salah satu tombol. Hasilnya null kalau dialog ditutup lewat tombol back.
Future<KuisSelesaiAksi?> tampilkanKuisSelesaiDialog(
  BuildContext context, {
  required int benar,
  required int totalLevel,
  required int bintang,
  required int bintangBaru,
  required int totalBintang,
  int maksBintang = 5,
}) {
  return showDialog<KuisSelesaiAksi>(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0xFF2A1B3D).withValues(alpha: 0.55),
    builder: (_) => KuisSelesaiDialog(
      benar: benar,
      totalLevel: totalLevel,
      bintang: bintang,
      bintangBaru: bintangBaru,
      totalBintang: totalBintang,
      maksBintang: maksBintang,
    ),
  );
}

/// Isi dialog "Kuis selesai!".
class KuisSelesaiDialog extends StatelessWidget {
  final int benar;
  final int totalLevel;
  final int bintang;
  final int bintangBaru;
  final int totalBintang;
  final int maksBintang;

  const KuisSelesaiDialog({
    super.key,
    required this.benar,
    required this.totalLevel,
    required this.bintang,
    required this.bintangBaru,
    required this.totalBintang,
    this.maksBintang = 5,
  });

  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _purple = Color(0xFF6C3FD6);
  static const Color _judul = Color(0xFF5B2FCB);
  static const Color _bintangIsi = Color(0xFFF5A623);
  static const Color _bintangKosong = Color(0xFFCDB982);
  static const Color _pillBg = Color(0xFFFFF0C4);

  @override
  Widget build(BuildContext context) {
    final terisi = bintang.clamp(0, maksBintang);

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Judul
            const Text(
              'Kuis selesai!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: _judul,
              ),
            ),
            const SizedBox(height: 10),

            // Ringkasan hasil
            Text(
              'Kamu benar $benar dari $totalLevel level.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
            const SizedBox(height: 14),

            // Baris bintang
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < maksBintang; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Icon(
                    i < terisi
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 38,
                    color: i < terisi ? _bintangIsi : _bintangKosong,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),

            // Pil: bintang yang didapat + total
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: _pillBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star_rounded, size: 16, color: _bintangIsi),
                  const SizedBox(width: 6),
                  Text(
                    '+$bintangBaru bintang, total $totalBintang',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Tombol "Main lagi"
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.pop(context, KuisSelesaiAksi.mainLagi),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _purple,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Main lagi',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Tombol "Kembali ke peta"
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.pop(context, KuisSelesaiAksi.kembaliKePeta),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _navy,
                  side: const BorderSide(color: _navy, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Kembali ke peta',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}