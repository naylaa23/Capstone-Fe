import 'package:flutter/material.dart';

/// Menampilkan dialog konfirmasi keluar.
/// Mengembalikan true jika pengguna memilih "Ya, keluar",
/// false/null jika memilih "Batal" atau menutup dialog.
Future<bool?> tampilkanDialogKeluar(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierColor: const Color(0x8C2A1B6B),
    builder: (_) => const DialogKeluar(),
  );
}

class DialogKeluar extends StatelessWidget {
  const DialogKeluar({super.key});

  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _label = Color(0xFF6B6490);
  static const Color _border = Color(0xFFE3DDF0);
  static const Color _pink = Color(0xFFD62F6B);
  static const Color _pinkSoft = Color(0xFFFFD9E6);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ikon
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: _pinkSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.logout_rounded, size: 28, color: _pink),
            ),
            const SizedBox(height: 16),

            // Judul
            const Text(
              'Keluar dari Qalamku?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
            const SizedBox(height: 8),

            // Keterangan
            const Text(
              'Kamu perlu masuk lagi dengan email dan kata sandi untuk belajar.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, height: 1.4, color: _label),
            ),
            const SizedBox(height: 20),

            // Ya, keluar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _pink,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Ya, keluar',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Batal
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _navy,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: _border, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Batal',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}