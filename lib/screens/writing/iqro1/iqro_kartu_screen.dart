import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'iqro_halaman_screen.dart';

/// Kartu berbingkai ungu: instruksi, contoh, dan kotak bacaan.
/// [data] = null berarti isi halaman belum tersedia.
class IqroKartu extends StatelessWidget {
  final IqroHalaman? data;

  const IqroKartu({super.key, required this.data});

  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _purple = Color(0xFF6C3FD6);

  // ---- Angka yang boleh diutak-atik ----
  //
  // ATURAN: _tinggiMinBaris harus lebih besar dari
  //   _ukuranHuruf x _jarakBaris + 2 x _ruangAtasBawah
  // Kalau tidak, huruf akan dikecilkan otomatis supaya muat.
  // Sekarang: 36 x 1.5 + 2 x 10 = 74, lebih kecil dari 76, jadi aman.

  /// Tinggi minimum satu baris. Kalau layar tidak cukup untuk semua baris
  /// dengan tinggi ini, kartu bisa digulir ke bawah.
  static const double _tinggiMinBaris = 76;

  /// Ukuran huruf di tabel.
  static const double _ukuranHuruf = 36;

  /// Jarak ruang di atas dan bawah huruf (height).
  static const double _jarakBaris = 1.5;

  /// Ruang kosong di atas dan di bawah tiap sel (dalam piksel).
  /// Ini yang menjauhkan harakat dari garis.
  static const double _ruangAtasBawah = 10;

  @override
  Widget build(BuildContext context) {
    final d = data;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _purple, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: d == null ? _kosong() : _isi(d),
      ),
    );
  }

  Widget _kosong() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Isi halaman ini belum tersedia',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
      ),
    );
  }

  Widget _isi(IqroHalaman d) {
    // Instruksi dan legend hanya digambar kalau ada isinya
    final adaInstruksi = d.instruksi.trim().isNotEmpty;
    final adaLegend = d.legend.isNotEmpty;

    return Column(
      children: [
        // Instruksi
        if (adaInstruksi) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Text(
              d.instruksi,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10.5,
                height: 1.35,
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1.5, color: _purple),
        ],

        // Baris contoh
        if (adaLegend) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final t in d.legend)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      t,
                      style: GoogleFonts.amiri(
                        fontSize: 34,
                        height: 1.5,
                        color: _navy,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1.5, color: _purple),
        ],

        // Kotak bacaan
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final jumlah = d.baris.length;
              final tinggiBagi = jumlah == 0 ? 0.0 : c.maxHeight / jumlah;
              final muat = tinggiBagi >= _tinggiMinBaris;

              Widget baris(int r) => _baris(
                    d.baris[r],
                    garisBawah: d.tampilkanGaris && r < d.baris.length - 1,
                    // Garis vertikal tidak dipakai di baris judul dan di
                    // baris yang didaftarkan di barisTanpaPembagi
                    pakaiPembagi: d.tampilkanGaris &&
                        !(d.adaJudul && r == 0) &&
                        !d.barisTanpaPembagi.contains(r),
                    hurufPerBalok: d.hurufPerBalok,
                  );

              // Layar cukup tinggi: baris dibagi rata mengisi kartu
              if (muat) {
                return Column(
                  children: [
                    for (int r = 0; r < jumlah; r++) Expanded(child: baris(r)),
                  ],
                );
              }

              // Layar kurang tinggi: tiap baris diberi tinggi minimum dan
              // kartu bisa digulir
              return SingleChildScrollView(
                child: Column(
                  children: [
                    for (int r = 0; r < jumlah; r++)
                      SizedBox(height: _tinggiMinBaris, child: baris(r)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Satu baris bacaan. RTL: sel pertama ada di paling kanan.
  Widget _baris(
    List<String> sel, {
    required bool garisBawah,
    required bool pakaiPembagi,
    required int? hurufPerBalok,
  }) {
    final setengah = sel.length ~/ 2;

    // Apakah ada garis vertikal sebelum sel ke-i?
    bool adaGarisSebelum(int i) {
      if (!pakaiPembagi || i == 0) return false;
      if (hurufPerBalok != null) return i % hurufPerBalok == 0;
      return i == setengah;
    }

    return Container(
      decoration: BoxDecoration(
        border: garisBawah
            ? Border(
                bottom: BorderSide(
                  color: _purple.withValues(alpha: 0.55),
                  width: 1,
                ),
              )
            : null,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < sel.length; i++) ...[
              if (adaGarisSebelum(i)) Container(width: 2, color: _purple),
              Expanded(
                child: Padding(
                  // Ruang kosong supaya harakat tidak menempel ke garis
                  padding: const EdgeInsets.symmetric(
                    vertical: _ruangAtasBawah,
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        sel[i],
                        style: GoogleFonts.amiri(
                          fontSize: _ukuranHuruf,
                          height: _jarakBaris,
                          color: _navy,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}