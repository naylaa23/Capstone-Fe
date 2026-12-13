import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'area_menulis_data.dart';

enum _BentukPosisi { tunggal, awal, tengah, akhir }

/// Garis tepi putus-putus berbentuk kotak membulat
class DashedBox extends CustomPainter {
  final Color color;
  final double radius;

  DashedBox({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(radius),
      ));

    for (final m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 7), paint);
        d += 12;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedBox old) =>
      old.color != color || old.radius != radius;
}

/// Dua garis bantu putus-putus di kotak menulis
class GarisBantu extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD1D5DB)
      ..strokeWidth = 1;

    for (final y in [0.3, 0.7]) {
      double x = 18;
      while (x < size.width - 18) {
        canvas.drawLine(
          Offset(x, size.height * y),
          Offset(x + 4, size.height * y),
          paint,
        );
        x += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Titik bernomor di tampilan "Contoh":
/// Menghitung koordinat asli tiap karakter Arab dan menyesuaikan titik hijau
/// (mulai garis) serta titik oranye (nuqthah) untuk seluruh 27 huruf.
class TitikPainter extends CustomPainter {
  final List<HurufMenulis> huruf;
  TitikPainter(this.huruf);

  static const Color _hijau = Color(0xFF1FA64A);
  static const Color _oranye = Color(0xFFFF7A00);

  static const Set<String> _tidakMenyambung = {
    'ا', 'أ', 'إ', 'آ', 'د', 'ذ', 'ر', 'ز', 'و', 'ؤ', 'ء',
  };

  _BentukPosisi _bentukHuruf(int i) {
    final sambungKanan =
        i > 0 && !_tidakMenyambung.contains(huruf[i - 1].arab);
    final sambungKiri = i < huruf.length - 1 &&
        !_tidakMenyambung.contains(huruf[i].arab);

    if (sambungKanan && sambungKiri) return _BentukPosisi.tengah;
    if (!sambungKanan && sambungKiri) return _BentukPosisi.awal;
    if (sambungKanan && !sambungKiri) return _BentukPosisi.akhir;
    return _BentukPosisi.tunggal;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final n = huruf.length;
    if (n == 0) return;

    final w = size.width;
    final h = size.height;
    final s = (w / 320).clamp(0.8, 1.3).toDouble();

    final kata = huruf.map((item) => item.arab).join();
    final tp = TextPainter(
      text: TextSpan(
        text: kata,
        style: const TextStyle(
          fontSize: 170,
          height: 1.3,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();

    // Skala identik dengan FittedBox(fit: BoxFit.scaleDown) + Padding(horizontal: 8)
    final scale = math.min(
      1.0,
      math.min(w / (tp.width + 16.0), h / tp.height),
    );
    final textLeft = (w - tp.width * scale) / 2;
    final textTop = (h - tp.height * scale) / 2;
    final baselineY = textTop +
        tp.computeDistanceToActualBaseline(TextBaseline.alphabetic) * scale;

    // Ambil bounding box tiap karakter
    final charRects = <Rect>[];
    int offset = 0;
    for (int i = 0; i < n; i++) {
      final len = huruf[i].arab.length;
      final boxes = tp.getBoxesForSelection(
        TextSelection(baseOffset: offset, extentOffset: offset + len),
      );
      offset += len;

      if (boxes.isNotEmpty) {
        double left = boxes.first.left;
        double right = boxes.first.right;
        double top = boxes.first.top;
        double bottom = boxes.first.bottom;
        for (final b in boxes.skip(1)) {
          left = math.min(left, b.left);
          right = math.max(right, b.right);
          top = math.min(top, b.top);
          bottom = math.max(bottom, b.bottom);
        }
        charRects.add(Rect.fromLTRB(
          textLeft + left * scale,
          textTop + top * scale,
          textLeft + right * scale,
          textTop + bottom * scale,
        ));
      } else if (charRects.isNotEmpty) {
        // Jika terjadi ligatur (mis. lam-alif), bagi kotak sebelumnya kanan-kiri
        final prev = charRects.removeLast();
        final midX = prev.center.dx;
        charRects.add(Rect.fromLTRB(midX, prev.top, prev.right, prev.bottom));
        charRects.add(Rect.fromLTRB(prev.left, prev.top, midX, prev.bottom));
      } else {
        charRects.add(Rect.fromCenter(
          center: Offset(w / 2, h * 0.53),
          width: 40,
          height: 60,
        ));
      }
    }

    int nomor = 1;

    // 1. Gambar titik hijau (awal tarikan garis tiap huruf)
    for (int i = 0; i < n; i++) {
      final start = _titikMulai(
        huruf[i].arab,
        _bentukHuruf(i),
        charRects[i],
        baselineY,
        scale,
      );
      _marker(canvas, start, _hijau, '${nomor++}', s);
    }

    // 2. Gambar titik oranye (nuqthah) per huruf
    for (int i = 0; i < n; i++) {
      final dots = _titikNuqthah(
        huruf[i],
        _bentukHuruf(i),
        charRects[i],
        baselineY,
        scale,
        s,
        h,
      );
      for (final p in dots) {
        _marker(canvas, p, _oranye, '${nomor++}', s);
      }
    }
  }

  /// Koordinat titik hijau (awal penulisan) yang disesuaikan dengan anatomi huruf
  Offset _titikMulai(
    String arab,
    _BentukPosisi pos,
    Rect r,
    double baselineY,
    double scale,
  ) {
    final isAkhir = pos == _BentukPosisi.akhir;
    final isTunggal = pos == _BentukPosisi.tunggal;

    switch (arab) {
      // Kelompok perahu / gigi (ba, ta, tsa, nun, ya)
      case 'ب':
      case 'ت':
      case 'ث':
        if (isTunggal) {
          return Offset(r.left + r.width * 0.88, baselineY - 16 * scale);
        }
        if (isAkhir) {
          return Offset(r.left + r.width * 0.90, baselineY - 12 * scale);
        }
        return Offset(r.left + r.width * 0.55, baselineY - 18 * scale);

      case 'ن':
        if (isTunggal || isAkhir) {
          return Offset(r.left + r.width * 0.85, baselineY - 18 * scale);
        }
        return Offset(r.left + r.width * 0.55, baselineY - 18 * scale);

      case 'ي':
        if (isTunggal || isAkhir) {
          return Offset(r.left + r.width * 0.78, baselineY - 16 * scale);
        }
        return Offset(r.left + r.width * 0.55, baselineY - 18 * scale);

      // Kelompok jim, ha, kha
      case 'ج':
      case 'ح':
      case 'خ':
        if (isTunggal) {
          return Offset(r.left + r.width * 0.30, baselineY - 24 * scale);
        }
        if (isAkhir) {
          return Offset(r.left + r.width * 0.84, baselineY - 18 * scale);
        }
        return Offset(r.left + r.width * 0.38, baselineY - 22 * scale);

      // Dal & Dzal
      case 'د':
      case 'ذ':
        return Offset(
          r.left + r.width * (isAkhir ? 0.72 : 0.62),
          baselineY - 28 * scale,
        );

      // Ra & Zay
      case 'ر':
      case 'ز':
        return Offset(r.left + r.width * 0.76, baselineY - 16 * scale);

      // Sin & Syin
      case 'س':
      case 'ش':
        return Offset(
          r.left + r.width * ((isTunggal || isAkhir) ? 0.90 : 0.84),
          baselineY - 16 * scale,
        );

      // Shad & Dhad
      case 'ص':
      case 'ض':
        return Offset(
          r.left + r.width * ((isTunggal || isAkhir) ? 0.56 : 0.45),
          baselineY - 4 * scale,
        );

      // Tha & Zha (mulai dari pangkal lengkungan bawah, lalu tiang vertikal)
      case 'ط':
      case 'ظ':
        return Offset(r.left + r.width * 0.36, baselineY - 4 * scale);

      // 'Ain & Ghain
      case 'ع':
      case 'غ':
        if (isTunggal) {
          return Offset(r.left + r.width * 0.68, baselineY - 28 * scale);
        }
        if (pos == _BentukPosisi.awal) {
          return Offset(r.left + r.width * 0.74, baselineY - 24 * scale);
        }
        return Offset(r.left + r.width * 0.82, baselineY - 6 * scale);

      // Fa & Qaf
      case 'ف':
      case 'ق':
        return Offset(
          r.left + r.width * ((isTunggal || isAkhir) ? 0.80 : 0.68),
          baselineY - 14 * scale,
        );

      // Kaf
      case 'ك':
        return Offset(
          r.left + r.width * ((isTunggal || isAkhir) ? 0.84 : 0.78),
          baselineY - 46 * scale,
        );

      // Lam
      case 'ل':
        return Offset(
          r.left + r.width * ((isTunggal || isAkhir) ? 0.80 : 0.62),
          baselineY - 48 * scale,
        );

      // Mim
      case 'م':
        return Offset(
          r.left + r.width * ((isTunggal || isAkhir) ? 0.72 : 0.65),
          baselineY - 12 * scale,
        );

      // Ha
      case 'ه':
        if (isAkhir) {
          return Offset(r.left + r.width * 0.82, baselineY - 4 * scale);
        }
        if (pos == _BentukPosisi.tengah) {
          return Offset(r.left + r.width * 0.75, baselineY - 8 * scale);
        }
        return Offset(r.left + r.width * 0.62, baselineY - 26 * scale);

      // Waw
      case 'و':
        return Offset(r.left + r.width * 0.68, baselineY - 20 * scale);

      default:
        return Offset(r.left + r.width * 0.75, baselineY - 14 * scale);
    }
  }

  /// Koordinat titik oranye (nuqthah) yang disesuaikan dengan kepala/mangkuk tiap huruf
  List<Offset> _titikNuqthah(
    HurufMenulis g,
    _BentukPosisi pos,
    Rect r,
    double baselineY,
    double scale,
    double s,
    double canvasH,
  ) {
    if (g.titikAtas == 0 && g.titikBawah == 0) return const [];

    final isTunggalOrAkhir =
        pos == _BentukPosisi.tunggal || pos == _BentukPosisi.akhir;

    double cx = r.center.dx;
    double yAtas = baselineY - 36 * scale;
    double yBawah = baselineY + 18 * scale;

    switch (g.arab) {
      case 'ن':
        if (isTunggalOrAkhir) {
          // Titik nun tunggal/akhir berada di dalam mangkuk, bukan tinggi di atas
          cx = r.left + r.width * 0.48;
          yAtas = baselineY - 12 * scale;
        } else {
          cx = r.left + r.width * 0.52;
          yAtas = baselineY - 36 * scale;
        }
        break;

      case 'ي':
        if (isTunggalOrAkhir) {
          // 2 titik ya tunggal/akhir berada di bawah lengkungan perut bawah
          cx = r.left + r.width * 0.48;
          yBawah = math.min(canvasH - 18.0, r.bottom + 8 * s);
        } else {
          cx = r.left + r.width * 0.52;
          yBawah = baselineY + 18 * scale;
        }
        break;

      case 'ش':
        // 3 titik syin berada di atas gigi sebelah kanan (bukan di atas mangkuk kiri)
        cx = r.left + r.width * (isTunggalOrAkhir ? 0.68 : 0.52);
        yAtas = baselineY - 36 * scale;
        break;

      case 'ض':
        // Titik dhad berada tepat di atas kepala oval di kanan
        cx = r.left + r.width * (isTunggalOrAkhir ? 0.72 : 0.58);
        yAtas = baselineY - 36 * scale;
        break;

      case 'ظ':
        // Titik zha berada di sebelah kanan tiang vertikal (tidak menabrak tiang)
        cx = r.left + r.width * 0.68;
        yAtas = baselineY - 36 * scale;
        break;

      case 'ف':
      case 'ق':
        // Titik fa & qaf berada tepat di atas kepala bulat di kanan
        cx = r.left + r.width * (isTunggalOrAkhir ? 0.76 : 0.54);
        yAtas = baselineY - 38 * scale;
        break;

      case 'غ':
        cx = r.left + r.width * (pos == _BentukPosisi.tunggal ? 0.56 : 0.55);
        yAtas =
            baselineY - (pos == _BentukPosisi.tunggal ? 44 : 38) * scale;
        break;

      case 'خ':
        cx = r.left + r.width * 0.52;
        yAtas = baselineY - 40 * scale;
        break;

      case 'ج':
        cx = r.left + r.width * 0.52;
        yBawah = baselineY + 18 * scale;
        break;

      case 'ذ':
        cx = r.left + r.width * 0.56;
        yAtas = baselineY - 44 * scale;
        break;

      case 'ز':
        cx = r.left + r.width * 0.70;
        yAtas = baselineY - 34 * scale;
        break;

      default:
        cx = r.left + r.width * (pos == _BentukPosisi.akhir ? 0.48 : 0.52);
        break;
    }

    yAtas = math.max(20.0, yAtas);
    yBawah = math.min(canvasH - 18.0, yBawah);

    final dotSpread = math.min(11.0 * s, math.max(7.0 * s, r.width * 0.18));
    final posisi = <Offset>[];

    if (g.titikAtas == 1) {
      posisi.add(Offset(cx, yAtas));
    } else if (g.titikAtas == 2) {
      posisi.addAll([
        Offset(cx - dotSpread, yAtas),
        Offset(cx + dotSpread, yAtas),
      ]);
    } else if (g.titikAtas >= 3) {
      posisi.addAll([
        Offset(cx - dotSpread, yAtas + 3 * s),
        Offset(cx + dotSpread, yAtas + 3 * s),
        Offset(cx, yAtas - 10 * s),
      ]);
    }

    if (g.titikBawah == 1) {
      posisi.add(Offset(cx, yBawah));
    } else if (g.titikBawah >= 2) {
      posisi.addAll([
        Offset(cx - dotSpread, yBawah),
        Offset(cx + dotSpread, yBawah),
      ]);
    }

    return posisi;
  }

  void _marker(Canvas canvas, Offset p, Color warna, String label, double s) {
    final r = 8.5 * s;
    canvas.drawCircle(p, r + 2, Paint()..color = Colors.white);
    canvas.drawCircle(p, r, Paint()..color = warna);

    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: r * 1.1,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant TitikPainter old) => true;
}

/// Coretan jari anak (dihaluskan)
class GoresPainter extends CustomPainter {
  final List<List<Offset>> goresan;
  GoresPainter(this.goresan);

  @override
  void paint(Canvas canvas, Size size) {
    final garis = Paint()
      ..color = const Color(0xFF6C3FD6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final titik = Paint()..color = const Color(0xFF6C3FD6);

    for (final g in goresan) {
      if (g.length == 1) {
        canvas.drawCircle(g.first, 4, titik);
        continue;
      }
      final path = Path()..moveTo(g.first.dx, g.first.dy);
      for (int i = 1; i < g.length - 1; i++) {
        final mid = Offset(
          (g[i].dx + g[i + 1].dx) / 2,
          (g[i].dy + g[i + 1].dy) / 2,
        );
        path.quadraticBezierTo(g[i].dx, g[i].dy, mid.dx, mid.dy);
      }
      path.lineTo(g.last.dx, g.last.dy);
      canvas.drawPath(path, garis);
    }
  }

  @override
  bool shouldRepaint(covariant GoresPainter old) => true;
}