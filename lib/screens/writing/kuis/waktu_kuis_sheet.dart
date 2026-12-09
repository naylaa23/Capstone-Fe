import 'package:flutter/material.dart';

/// Pilihan yang diambil anak dari sheet "Waktu habis!".
enum WaktuKuisAksi { cobaLagi, kembaliKeLevel }

/// Menampilkan bottom sheet "Waktu habis!" dan mengembalikan pilihan anak.
/// Hasilnya null kalau sheet ditutup tanpa memilih (mis. ditarik ke bawah).
///
/// Contoh pemakaian:
/// ```dart
/// final aksi = await tampilkanWaktuKuisSheet(
///   context,
///   bacaan: 'na-sha-ra',
/// );
/// if (aksi == WaktuKuisAksi.cobaLagi) {
///   // ulangi timer
/// } else if (aksi == WaktuKuisAksi.kembaliKeLevel) {
///   Navigator.pop(context);
/// }
/// ```
Future<WaktuKuisAksi?> tampilkanWaktuKuisSheet(
  BuildContext context, {
  String? bacaan,
  int sisaDetik = 0,
}) {
  return showModalBottomSheet<WaktuKuisAksi>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0xFF2A1B3D).withValues(alpha: 0.55),
    builder: (_) => WaktuKuisSheet(bacaan: bacaan, sisaDetik: sisaDetik),
  );
}

/// Isi bottom sheet "Waktu habis!".
class WaktuKuisSheet extends StatelessWidget {
  /// Cara baca latin, mis. "na-sha-ra". null = baris bacaan disembunyikan.
  final String? bacaan;

  /// Sisa waktu dalam detik yang ditampilkan di sheet.
  final int sisaDetik;

  const WaktuKuisSheet({
    super.key,
    this.bacaan,
    this.sisaDetik = 0,
  });

  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _yellow = Color(0xFFFFD23F);
  static const Color _orangeDark = Color(0xFFC8440F);
  static const Color _handle = Color(0xFFB8941F);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: _yellow,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Garis kecil di atas sheet
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: _handle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),

              // Ikon jam
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: _orangeDark,
                ),
                child: const Icon(
                  Icons.access_time_rounded,
                  size: 34,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),

              // Judul
              const Text(
                'Waktu habis!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 10),

              // Pesan
              const Text(
                'Tenang, kamu bisa coba lagi.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              if (bacaan != null && bacaan!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  'Bacaannya: $bacaan.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _navy,
                  ),
                ),
              ],
              const SizedBox(height: 20),

              // Sisa waktu
              Text(
                'Sisa waktu $sisaDetik detik',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 22),

              // Tombol "Coba lagi"
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.pop(context, WaktuKuisAksi.cobaLagi),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _orangeDark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Coba lagi',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Tombol "Kembali ke Level"
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton(
                  onPressed: () =>
                      Navigator.pop(context, WaktuKuisAksi.kembaliKeLevel),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _navy,
                    side: const BorderSide(color: _navy, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Kembali ke Level',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}