import 'package:flutter/material.dart';

/// Menampilkan dialog "Masih dalam pengembangan" untuk jilid yang belum
/// bisa dibuka.
///
/// [jilid]         jilid yang diketuk, mis. 3.
/// [jilidTerbuka]  jilid 1..N yang sudah bisa dibuka, mis. 2.
Future<void> tampilkanJilidBelumTersedia(
  BuildContext context, {
  required int jilid,
  required int jilidTerbuka,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: const Color(0xFF2A1B3D).withValues(alpha: 0.55),
    builder: (_) => _DialogPengembangan(
      jilid: jilid,
      jilidTerbuka: jilidTerbuka,
    ),
  );
}

class _DialogPengembangan extends StatelessWidget {
  final int jilid;
  final int jilidTerbuka;

  const _DialogPengembangan({
    required this.jilid,
    required this.jilidTerbuka,
  });

  static const Color _navy = Color(0xFF231A4A);
  static const Color _ungu = Color(0xFF4A2BB8);
  static const Color _lingkaran = Color(0xFFE6DDFB);

  // "jilid 1", "jilid 1 dan 2", atau "jilid 1 sampai 4"
  String get _jilidYangAda {
    if (jilidTerbuka <= 1) return 'jilid 1';
    if (jilidTerbuka == 2) return 'jilid 1 dan 2';
    return 'jilid 1 sampai $jilidTerbuka';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ikon kunci pas
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: _lingkaran,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.build_outlined,
                size: 28,
                color: _ungu,
              ),
            ),
            const SizedBox(height: 16),

            // Judul
            const Text(
              'Masih dalam pengembangan',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
            const SizedBox(height: 10),

            // Penjelasan
            Text(
              'Jilid $jilid belum bisa dibuka.\nYuk belajar $_jilidYangAda dulu!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                height: 1.5,
                fontWeight: FontWeight.w700,
                color: _navy,
              ),
            ),
            const SizedBox(height: 20),

            // Tombol
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _ungu,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Oke, paham',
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