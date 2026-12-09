import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Menampilkan bottom sheet kuning "Hampir tepat!".
///
/// [pesan]          baris penjelasan di bawah judul, mis.
///                  ['Huruf awal dibaca "ji", seharusnya "ja".'].
/// [terdengar]      tulisan Arab hasil tangkapan suara anak. null = kartu
///                  putih disembunyikan.
/// [percobaan]      percobaan ke berapa (tampil "Percobaan 1 dari 3").
/// [maksPercobaan]  batas percobaan.
/// [onDengarContoh] dipanggil saat "Dengar contoh" ditekan. Sheet tetap
///                  terbuka supaya anak bisa mendengar lalu menekan
///                  "Coba lagi".
///
/// Hasil: true = anak menekan "Coba lagi"; null = sheet ditutup tanpa memilih.
Future<bool?> tampilkanHampirKuisSheet(
  BuildContext context, {
  required List<String> pesan,
  String? terdengar,
  required int percobaan,
  int maksPercobaan = 3,
  VoidCallback? onDengarContoh,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0xFF2A1B3D).withValues(alpha: 0.55),
    builder: (_) => HampirKuisSheet(
      pesan: pesan,
      terdengar: terdengar,
      percobaan: percobaan,
      maksPercobaan: maksPercobaan,
      onDengarContoh: onDengarContoh,
    ),
  );
}

/// Isi bottom sheet "Hampir tepat!".
class HampirKuisSheet extends StatelessWidget {
  final List<String> pesan;
  final String? terdengar;
  final int percobaan;
  final int maksPercobaan;
  final VoidCallback? onDengarContoh;

  const HampirKuisSheet({
    super.key,
    required this.pesan,
    this.terdengar,
    required this.percobaan,
    this.maksPercobaan = 3,
    this.onDengarContoh,
  });

  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _yellow = Color(0xFFFFD23F);
  static const Color _orangeDark = Color(0xFFC8440F);
  static const Color _handle = Color(0xFFB8941F);
  static const Color _hurufWarna = Color(0xFF231A4A);

  @override
  Widget build(BuildContext context) {
    // Percobaan tidak ditampilkan melebihi batas (mis. "4 dari 3").
    final ke = percobaan.clamp(1, maksPercobaan);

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

              // Ikon ulang
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: _orangeDark,
                ),
                child: const Icon(
                  Icons.refresh_rounded,
                  size: 36,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),

              // Judul
              const Text(
                'Hampir tepat!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 10),

              // Baris penjelasan + nomor percobaan
              for (final baris in pesan) ...[
                Text(
                  baris,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _navy,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                'Percobaan $ke dari $maksPercobaan',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 14),

              // Kartu putih: "Terdengar:" + tulisan yang tertangkap
              if (terdengar != null && terdengar!.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'Terdengar:',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              terdengar!,
                              textDirection: TextDirection.rtl,
                              style: GoogleFonts.amiri(
                                fontSize: 40,
                                height: 1.5,
                                color: _hurufWarna,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Tombol "Coba lagi"
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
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

              // Tombol "Dengar contoh"
              if (onDengarContoh != null) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton(
                    onPressed: onDengarContoh,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _navy,
                      side: const BorderSide(color: _navy, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Dengar contoh',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}