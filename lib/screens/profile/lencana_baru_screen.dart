import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'lencana_screen.dart';

/// Layar perayaan saat anak mendapat lencana baru.
///
/// Contoh memanggil (mis. setelah anak menyelesaikan Iqro 1):
///
///   final lanjut = await Navigator.push<bool>(
///     context,
///     MaterialPageRoute(builder: (_) => const LencanaBaruScreen()),
///   );
///   if (lanjut == true && context.mounted) {
///     // buka Iqro 2 di sini
///   }
///
/// Tanpa parameter, layar ini menampilkan lencana "Lancar Membaca Iqro 1".
/// Untuk lencana lain, isi [judul], [keterangan], [ikon], dan [teksTombol].
class LencanaBaruScreen extends StatefulWidget {
  final String judul;
  final String keterangan;
  final IconData ikon;
  final String teksTombol;

  /// Kalau null: layar ditutup dengan hasil true (Navigator.pop(context, true)).
  final VoidCallback? onLanjut;

  /// Kalau null: membuka layar daftar lencana.
  final VoidCallback? onLihatSemua;

  const LencanaBaruScreen({
    super.key,
    this.judul = 'Lancar Membaca Iqro 1',
    this.keterangan = 'Kamu sudah menyelesaikan Iqro 1. Lanjut ke Iqro 2 ya!',
    this.ikon = Icons.menu_book_rounded,
    this.teksTombol = 'Lanjut belajar Iqro 2',
    this.onLanjut,
    this.onLihatSemua,
  });

  @override
  State<LencanaBaruScreen> createState() => _LencanaBaruScreenState();
}

class _LencanaBaruScreenState extends State<LencanaBaruScreen>
    with SingleTickerProviderStateMixin {
  static const Color _background = Color(0xFFFFF3D6);
  static const Color _navy = Color(0xFF231A4A);
  static const Color _abuTeks = Color(0xFF7A7595);
  static const Color _ungu = Color(0xFF4A2BB8);

  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  // Konfeti turun pelan dan muncul, medali "membal", lalu teks muncul
  late final Animation<double> _konfeti = CurvedAnimation(
    parent: _anim,
    curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
  );
  late final Animation<double> _medali = CurvedAnimation(
    parent: _anim,
    curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
  );
  late final Animation<double> _skalaMedali =
      Tween<double>(begin: 0.4, end: 1.0).animate(_medali);
  late final Animation<double> _teks = CurvedAnimation(
    parent: _anim,
    curve: const Interval(0.35, 1.0, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _lanjut() {
    final aksi = widget.onLanjut;
    if (aksi != null) {
      aksi();
    } else {
      Navigator.pop(context, true);
    }
  }

  void _lihatSemua() {
    final aksi = widget.onLihatSemua;
    if (aksi != null) {
      aksi();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LencanaScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Stack(
        children: [
          // Konfeti di belakang semua isi
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _konfeti,
                builder: (_, __) {
                  final t = _konfeti.value.clamp(0.0, 1.0).toDouble();
                  return Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, -36 * (1 - t)),
                      child: const CustomPaint(painter: _KonfetiPainter()),
                    ),
                  );
                },
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FadeTransition(
                        opacity: _teks,
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Hore! Kamu dapat',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: _abuTeks,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Lencana Baru!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: _navy,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),

                      ScaleTransition(
                        scale: _skalaMedali,
                        child: _medaliWidget(),
                      ),
                      const SizedBox(height: 20),

                      FadeTransition(
                        opacity: _teks,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.judul,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: _navy,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.keterangan,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                                color: _abuTeks,
                              ),
                            ),
                            const SizedBox(height: 36),
                            SizedBox(
                              width: double.infinity,
                              child: _TombolKuning(
                                teks: widget.teksTombol,
                                onTap: _lanjut,
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextButton(
                              onPressed: _lihatSemua,
                              child: const Text(
                                'Lihat semua lencana',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: _ungu,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Medali: lingkaran bertingkat + pita + ikon putih di tengah
  Widget _medaliWidget() {
    return SizedBox(
      width: 200,
      height: 205,
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _MedaliPainter()),
          ),
          // Pusat medali di (100, 90); ikon 62 -> kiri 69, atas 59
          Positioned(
            left: 69,
            top: 59,
            child: Icon(widget.ikon, size: 62, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

/// Tombol kuning dengan tepi bawah lebih gelap (efek timbul).
/// Saat ditekan, tombol bergeser ke bawah.
class _TombolKuning extends StatefulWidget {
  final String teks;
  final VoidCallback onTap;

  const _TombolKuning({required this.teks, required this.onTap});

  @override
  State<_TombolKuning> createState() => _TombolKuningState();
}

class _TombolKuningState extends State<_TombolKuning> {
  static const Color _kuning = Color(0xFFFFC62E);
  static const Color _kuningGelap = Color(0xFFEFA400);
  static const Color _navy = Color(0xFF231A4A);

  static const double _tinggi = 52;
  static const double _tepi = 4;

  bool _ditekan = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _ditekan = true),
      onTapUp: (_) => setState(() => _ditekan = false),
      onTapCancel: () => setState(() => _ditekan = false),
      onTap: widget.onTap,
      child: SizedBox(
        height: _tinggi + _tepi,
        child: Stack(
          children: [
            // Tepi bawah (lebih gelap)
            Positioned.fill(
              top: _tepi,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _kuningGelap,
                  borderRadius: BorderRadius.circular(_tinggi / 2),
                ),
              ),
            ),
            // Permukaan tombol
            AnimatedPositioned(
              duration: const Duration(milliseconds: 80),
              left: 0,
              right: 0,
              top: _ditekan ? _tepi : 0,
              height: _tinggi,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _kuning,
                  borderRadius: BorderRadius.circular(_tinggi / 2),
                ),
                child: Text(
                  widget.teks,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _navy,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lingkaran bertingkat (kuning muda, kuning, oranye) + dua pita di bawahnya.
class _MedaliPainter extends CustomPainter {
  const _MedaliPainter();

  static const Color _luar = Color(0xFFFFE9A8);
  static const Color _tengah = Color(0xFFFFDD7A);
  static const Color _dalam = Color(0xFFFF9A4D);
  static const Color _pitaKiri = Color(0xFFE0215B);
  static const Color _pitaKanan = Color(0xFFFF6B9F);

  @override
  void paint(Canvas canvas, Size size) {
    final pusat = Offset(size.width / 2, 90);

    canvas.drawCircle(pusat, 84, Paint()..color = _luar);
    canvas.drawCircle(pusat, 68, Paint()..color = _tengah);

    // Pita digambar sebelum lingkaran oranye supaya muncul dari baliknya
    _pita(canvas, pusat + const Offset(-24, 36), -0.1, _pitaKiri);
    _pita(canvas, pusat + const Offset(24, 36), 0.1, _pitaKanan);

    canvas.drawCircle(pusat, 58, Paint()..color = _dalam);
  }

  void _pita(Canvas canvas, Offset atas, double sudut, Color warna) {
    // Pita dengan ujung bawah bergerigi (huruf V)
    final path = Path()
      ..moveTo(-16, 0)
      ..lineTo(16, 0)
      ..lineTo(16, 66)
      ..lineTo(0, 52)
      ..lineTo(-16, 66)
      ..close();

    canvas.save();
    canvas.translate(atas.dx, atas.dy);
    canvas.rotate(sudut);
    canvas.drawPath(path, Paint()..color = warna);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

enum _Bentuk { bintang, lingkaran, pita }

class _Konfeti {
  final double x; // posisi 0..1 dari lebar layar
  final double y; // posisi 0..1 dari tinggi layar
  final _Bentuk bentuk;
  final Color warna;
  final double ukuran;
  final double sudut; // putaran dalam radian (bintang dan pita)

  const _Konfeti(
    this.x,
    this.y,
    this.bentuk,
    this.warna,
    this.ukuran, [
    this.sudut = 0,
  ]);
}

/// Konfeti: bintang, lingkaran, dan pita kecil warna-warni.
class _KonfetiPainter extends CustomPainter {
  const _KonfetiPainter();

  static const Color _ungu = Color(0xFFA78BFA);
  static const Color _pink = Color(0xFFFF5C9E);
  static const Color _oranye = Color(0xFFFF9A4D);
  static const Color _kuning = Color(0xFFFFD43B);
  static const Color _hijau = Color(0xFF3CCB7F);

  static const List<_Konfeti> _daftar = [
    _Konfeti(0.09, 0.09, _Bentuk.bintang, _ungu, 14, 0.2),
    _Konfeti(0.57, 0.10, _Bentuk.lingkaran, _oranye, 9),
    _Konfeti(0.88, 0.11, _Bentuk.pita, _pink, 10, 0.9),
    _Konfeti(0.32, 0.13, _Bentuk.lingkaran, _kuning, 9),
    _Konfeti(0.06, 0.20, _Bentuk.pita, _pink, 10, 0.3),
    _Konfeti(0.36, 0.17, _Bentuk.pita, _ungu, 10, -0.4),
    _Konfeti(0.42, 0.17, _Bentuk.lingkaran, _ungu, 8),
    _Konfeti(0.27, 0.26, _Bentuk.pita, _kuning, 8, 1.4),
    _Konfeti(0.81, 0.23, _Bentuk.lingkaran, _kuning, 7),
    _Konfeti(0.82, 0.32, _Bentuk.pita, _hijau, 9, 1.2),
    _Konfeti(0.05, 0.31, _Bentuk.bintang, _pink, 14, 0.1),
    _Konfeti(0.07, 0.36, _Bentuk.bintang, _pink, 14, -0.2),
    _Konfeti(0.95, 0.34, _Bentuk.pita, _pink, 9, 0.6),
    _Konfeti(0.86, 0.40, _Bentuk.pita, _ungu, 9, 1.5),
    _Konfeti(0.18, 0.44, _Bentuk.lingkaran, _hijau, 10),
    _Konfeti(0.28, 0.46, _Bentuk.lingkaran, _oranye, 9),
    _Konfeti(0.95, 0.46, _Bentuk.bintang, _oranye, 15, 0.3),
    _Konfeti(0.08, 0.52, _Bentuk.lingkaran, _pink, 10),
    _Konfeti(0.12, 0.53, _Bentuk.bintang, _hijau, 15, -0.3),
    _Konfeti(0.23, 0.54, _Bentuk.bintang, _kuning, 15, 0.2),
    _Konfeti(0.40, 0.53, _Bentuk.lingkaran, _ungu, 8),
    _Konfeti(0.60, 0.50, _Bentuk.bintang, _pink, 14, -0.1),
    _Konfeti(0.53, 0.50, _Bentuk.pita, _ungu, 8, 1.0),
    _Konfeti(0.09, 0.56, _Bentuk.pita, _oranye, 8, 0.7),
    _Konfeti(0.19, 0.56, _Bentuk.lingkaran, _hijau, 10),
    _Konfeti(0.39, 0.56, _Bentuk.lingkaran, _pink, 8),
    _Konfeti(0.91, 0.57, _Bentuk.pita, _kuning, 8, 1.0),
    _Konfeti(0.70, 0.59, _Bentuk.bintang, _hijau, 16, 0.2),
    _Konfeti(0.18, 0.61, _Bentuk.bintang, _kuning, 15, -0.2),
    _Konfeti(0.12, 0.63, _Bentuk.pita, _oranye, 8, 0.5),
    _Konfeti(0.50, 0.64, _Bentuk.bintang, _ungu, 15, 0.3),
    _Konfeti(0.67, 0.63, _Bentuk.lingkaran, _hijau, 8),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final k in _daftar) {
      final pusat = Offset(k.x * size.width, k.y * size.height);
      final cat = Paint()..color = k.warna;

      switch (k.bentuk) {
        case _Bentuk.lingkaran:
          canvas.drawCircle(pusat, k.ukuran / 2, cat);
          break;
        case _Bentuk.bintang:
          _gambarBintang(canvas, pusat, k.ukuran / 2, k.sudut, cat);
          break;
        case _Bentuk.pita:
          canvas.save();
          canvas.translate(pusat.dx, pusat.dy);
          canvas.rotate(k.sudut);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: k.ukuran * 0.4,
                height: k.ukuran,
              ),
              Radius.circular(k.ukuran * 0.2),
            ),
            cat,
          );
          canvas.restore();
          break;
      }
    }
  }

  void _gambarBintang(
    Canvas canvas,
    Offset pusat,
    double radius,
    double sudut,
    Paint cat,
  ) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.45;
      final a = sudut - math.pi / 2 + i * math.pi / 5;
      final titik = Offset(
        pusat.dx + r * math.cos(a),
        pusat.dy + r * math.sin(a),
      );
      if (i == 0) {
        path.moveTo(titik.dx, titik.dy);
      } else {
        path.lineTo(titik.dx, titik.dy);
      }
    }
    path.close();
    canvas.drawPath(path, cat);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}