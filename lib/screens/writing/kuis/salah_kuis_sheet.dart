import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Menampilkan bottom sheet "Belum tepat".
///
/// [pesan]         baris penjelasan di bawah judul (boleh 1-3 baris).
/// [hurufBenar]    tulisan yang benar, tampil di kartu putih.
/// [labelBenar]    tag oranye di sebelah tulisan, mis. "awal". null = tanpa tag.
/// [onDengarSuara] dipanggil saat "Dengar suaranya lagi" ditekan.
///                 Kalau null, tombol itu disembunyikan.
Future<void> tampilkanSalahKuisSheet(
  BuildContext context, {
  required List<String> pesan,
  required String hurufBenar,
  String? labelBenar,
  VoidCallback? onDengarSuara,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0xFF2A1B3D).withValues(alpha: 0.55),
    builder: (_) => SalahKuisSheet(
      pesan: pesan,
      hurufBenar: hurufBenar,
      labelBenar: labelBenar,
      onDengarSuara: onDengarSuara,
    ),
  );
}

class SalahKuisSheet extends StatelessWidget {
  final List<String> pesan;
  final String hurufBenar;
  final String? labelBenar;
  final VoidCallback? onDengarSuara;

  const SalahKuisSheet({
    super.key,
    required this.pesan,
    required this.hurufBenar,
    this.labelBenar,
    this.onDengarSuara,
  });

  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _pinkSheet = Color(0xFFFBD3E6);
  static const Color _pinkTua = Color(0xFFC2185B);
  static const Color _orangeTag = Color(0xFFFF9A4D);
  static const Color _handle = Color(0xFFB59AB0);
  static const Color _hurufWarna = Color(0xFF231A4A);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: _pinkSheet,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: _handle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),

              // Ikon silang
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: _pinkTua,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 36,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),

              const Text(
                'Belum tepat',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 10),

              // Baris penjelasan
              for (int i = 0; i < pesan.length; i++) ...[
                if (i > 0) const SizedBox(height: 2),
                Text(
                  pesan[i],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _navy,
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // Kartu putih: tulisan yang benar + tag
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          hurufBenar,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.amiri(
                            fontSize: 46,
                            height: 1.5,
                            color: _hurufWarna,
                          ),
                        ),
                      ),
                    ),
                    if (labelBenar != null) ...[
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: _orangeTag,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          labelBenar!,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Tombol "Coba lagi"
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _pinkTua,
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

              // Tombol "Dengar suaranya lagi"
              if (onDengarSuara != null) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton(
                    onPressed: onDengarSuara,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _navy,
                      side: const BorderSide(color: _navy, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Dengar suaranya lagi',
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