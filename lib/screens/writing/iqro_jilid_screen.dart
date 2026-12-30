import 'package:flutter/material.dart';

import 'iqro1/iqro_router_screen.dart';
import 'iqro2/iqro_router_screen.dart';
import 'iqro_pengembangan_dialog.dart';

/// Layar untuk memilih Iqro Jilid 1 sampai 6.
/// Jilid 1 dan 2 sudah terbuka, jilid lain menampilkan dialog
/// "Masih dalam pengembangan".
class IqroJilidScreen extends StatelessWidget {
  const IqroJilidScreen({super.key});

  static const Color _background = Color(0xFFFFF3D6);
  static const Color _navy = Color(0xFF231A4A);
  static const Color _purple = Color(0xFF6C3FD6);
  static const Color _purpleDark = Color(0xFF4A2BB8);
  static const Color _abuTeks = Color(0xFF7A7595);
  static const Color _kuning = Color(0xFFFFD43B);
  static const Color _pink = Color(0xFFF9B4D0);

  // Warna kartu yang masih terkunci
  static const Color _kunciBg = Color(0xFFF2EBD2);
  static const Color _kunciGaris = Color(0xFFCFC8B0);
  static const Color _kunciTeks = Color(0xFFA39DBB);
  static const Color _kunciPil = Color(0xFFE6DFC4);

  static const int _jumlahJilid = 6;
  static const int _jilidTerbuka = 2; // jilid 1..N sudah bisa dibuka

   /// Layar tujuan tiap jilid. Tambahkan jilid baru di sini.
  Widget? _tujuan(int jilid) {
    switch (jilid) {
      case 1:
        return iqroHalamanScreen(1);
      case 2:
        return iqroJilid2Screen(1); 
      default:
        return null;
    }
  }
  Color _warna(int jilid) => jilid == 1 ? _kuning : _pink;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => Navigator.maybePop(context),
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child:
                            Icon(Icons.chevron_left, size: 26, color: _navy),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Text(
                    'Membaca Iqra',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _purple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const Text(
                'Pilih jilid',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Mulai dari Jilid 1 dan 2 dulu, ya',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _abuTeks,
                ),
              ),
              const SizedBox(height: 18),

              // Kartu jilid, 2 kolom
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1.05,
                  padding: EdgeInsets.zero,
                  children: [
                    for (int j = 1; j <= _jumlahJilid; j++)
                      j <= _jilidTerbuka
                          ? _kartuAktif(context, j)
                          : _kartuTerkunci(context, j),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Kartu jilid yang sudah bisa dibuka
  Widget _kartuAktif(BuildContext context, int jilid) {
    return Material(
      color: _warna(jilid),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: _purple, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          final tujuan = _tujuan(jilid);
          if (tujuan == null) return;
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => tujuan),
          );
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$jilid',
                style: const TextStyle(
                  fontSize: 36,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Jilid $jilid',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _purpleDark,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.play_arrow_rounded,
                        size: 14, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'Mulai',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Kartu jilid yang masih terkunci (garis putus-putus, "Segera hadir").
  // Diketuk -> dialog "Masih dalam pengembangan".
  Widget _kartuTerkunci(BuildContext context, int jilid) {
    return GestureDetector(
      onTap: () => tampilkanJilidBelumTersedia(
        context,
        jilid: jilid,
        jilidTerbuka: _jilidTerbuka,
      ),
      child: CustomPaint(
        painter: const _GarisPutus(color: _kunciGaris, radius: 20),
        child: Container(
          decoration: BoxDecoration(
            color: _kunciBg,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$jilid',
                style: const TextStyle(
                  fontSize: 36,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: _kunciTeks,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Jilid $jilid',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _kunciTeks,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _kunciPil,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline_rounded,
                        size: 13, color: _kunciTeks),
                    SizedBox(width: 4),
                    Text(
                      'Segera hadir',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _kunciTeks,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Garis putus-putus berbentuk persegi membulat.
class _GarisPutus extends CustomPainter {
  final Color color;
  final double radius;

  const _GarisPutus({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.8),
          Radius.circular(radius),
        ),
      );

    for (final metrik in path.computeMetrics()) {
      double jarak = 0;
      while (jarak < metrik.length) {
        canvas.drawPath(metrik.extractPath(jarak, jarak + 6), paint);
        jarak += 10; // 6 garis, 4 jeda
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GarisPutus old) =>
      old.color != color || old.radius != radius;
}