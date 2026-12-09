import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Menampilkan bottom sheet hijau saat jawaban benar.
///
/// [judul]      mis. "Bacaanmu tepat!"
/// [subjudul]   mis. "Terdengar: ja-la-sa". null = disembunyikan.
/// [tulisan]    tulisan Arab yang benar, tampil di kartu putih.
/// [bintang]    jumlah bintang yang didapat. 0 = baris bintang disembunyikan.
/// [teksTombol] mis. "Lanjut ke level 10" atau "Selesai".
///
/// Sheet tidak bisa ditutup dengan ditarik atau diketuk di luar, jadi anak
/// harus menekan tombol. Future selesai saat tombol ditekan.
Future<void> tampilkanBenarKuisSheet(
  BuildContext context, {
  required String judul,
  String? subjudul,
  required String tulisan,
  int bintang = 0,
  required String teksTombol,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0xFF2A1B3D).withValues(alpha: 0.55),
    builder: (_) => BenarKuisSheet(
      judul: judul,
      subjudul: subjudul,
      tulisan: tulisan,
      bintang: bintang,
      teksTombol: teksTombol,
    ),
  );
}

/// Isi bottom sheet "jawaban benar".
class BenarKuisSheet extends StatelessWidget {
  final String judul;
  final String? subjudul;
  final String tulisan;
  final int bintang;
  final String teksTombol;

  const BenarKuisSheet({
    super.key,
    required this.judul,
    this.subjudul,
    required this.tulisan,
    this.bintang = 0,
    required this.teksTombol,
  });

  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _hijauSheet = Color(0xFF8EF0AE);
  static const Color _hijauTua = Color(0xFF1B7F3B);
  static const Color _handle = Color(0xFF5DBB7C);
  static const Color _hurufWarna = Color(0xFF231A4A);
  static const Color _bintangWarna = Color(0xFFFFB800);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: _hijauSheet,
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

              // Ikon centang
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: _hijauTua,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 38,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),

              // Judul
              Text(
                judul,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: _navy,
                ),
              ),
              if (subjudul != null && subjudul!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  subjudul!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _navy,
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // Kartu putih: tulisan yang benar + bintang
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        tulisan,
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.amiri(
                          fontSize: 46,
                          height: 1.5,
                          color: _hurufWarna,
                        ),
                      ),
                    ),
                    if (bintang > 0) ...[
                      const SizedBox(height: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 20, color: _bintangWarna),
                          const SizedBox(width: 6),
                          Text(
                            '+$bintang bintang',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: _navy,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Tombol lanjut
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _hijauTua,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    teksTombol,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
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