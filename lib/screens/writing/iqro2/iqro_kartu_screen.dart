import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'iqro_halaman_screen.dart';

/// Kartu berbingkai ungu: instruksi, contoh, dan kotak bacaan.
/// [data] = null berarti isi halaman belum tersedia.
/// [tebal] = true memakai huruf tebal dan besar (dipakai Jilid 2).
class IqroKartu extends StatelessWidget {
  final IqroHalaman? data;
  final bool tebal;

  const IqroKartu({super.key, required this.data, this.tebal = false});

  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _purple = Color(0xFF6C3FD6);

  // ---- Angka yang boleh diutak-atik ----
  //
  // ATURAN: tinggi minimum baris harus lebih besar dari
  //   ukuran huruf x jarak baris + 2 x ruang atas-bawah
  // Kalau tidak, huruf akan dikecilkan otomatis supaya muat.
  //   Normal (Jilid 1): 36 x 1.5 + 2 x 10 = 74  -> minimum 76
  //   Tebal  (Jilid 2): 44 x 1.5 + 2 x 10 = 86  -> minimum 88

  double get _tinggiMinBaris => tebal ? 88 : 76;
  double get _ukuranHuruf => tebal ? 44 : 36;
  double get _jarakBaris => 1.5;
  double get _ruangAtasBawah => 10;
  FontWeight get _bobotHuruf => tebal ? FontWeight.w700 : FontWeight.w400;
  Color get _latar => tebal ? const Color(0xFFFFFDF3) : Colors.white;

  @override
  Widget build(BuildContext context) {
    final d = data;

    return Container(
      decoration: BoxDecoration(
        color: _latar,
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
                        fontWeight: _bobotHuruf,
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
        Expanded(child: _kotakBacaan(d)),
      ],
    );
  }

  // Susun semua baris. Baris yang ditutupi kotak tengah digabung menjadi
  // satu blok (sisi kanan | kotak | sisi kiri).
  Widget _kotakBacaan(IqroHalaman d) {
    final k = d.kotakTengah;
    final item = <(Widget, int)>[]; // (widget, jumlah baris yang dipakai)

    int r = 0;
    while (r < d.baris.length) {
      if (k != null && r == k.dariBaris) {
        final sampai = k.sampaiBaris < d.baris.length
            ? k.sampaiBaris
            : d.baris.length - 1;
        item.add((
          _blokKotak(
            d,
            k,
            sampai,
            garisBawah: d.tampilkanGaris && sampai < d.baris.length - 1,
          ),
          sampai - r + 1,
        ));
        r = sampai + 1;
      } else {
        item.add((
          _baris(
            d.baris[r],
            garisBawah: d.tampilkanGaris && r < d.baris.length - 1,
            // Garis vertikal tidak dipakai di baris judul dan di
            // baris yang didaftarkan di barisTanpaPembagi
            pakaiPembagi: d.tampilkanGaris &&
                !(d.adaJudul && r == 0) &&
                !d.barisTanpaPembagi.contains(r),
            hurufPerBalok: d.hurufPerBalok,
          ),
          1,
        ));
        r++;
      }
    }

    final totalUnit = item.fold<int>(0, (a, e) => a + e.$2);

    return LayoutBuilder(
      builder: (context, c) {
        final tinggiBagi = totalUnit == 0 ? 0.0 : c.maxHeight / totalUnit;
        final muat = tinggiBagi >= _tinggiMinBaris;

        // Layar cukup tinggi: baris dibagi rata mengisi kartu
        if (muat) {
          return Column(
            children: [
              for (final e in item) Expanded(flex: e.$2, child: e.$1),
            ],
          );
        }

        // Layar kurang tinggi: tiap baris diberi tinggi minimum dan
        // kartu bisa digulir
        return SingleChildScrollView(
          child: Column(
            children: [
              for (final e in item)
                SizedBox(height: _tinggiMinBaris * e.$2, child: e.$1),
            ],
          ),
        );
      },
    );
  }

  // Satu sel huruf dengan ruang kosong di atas dan bawah.
  Widget _sel(String teks) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: _ruangAtasBawah),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            teks,
            style: GoogleFonts.amiri(
              fontSize: _ukuranHuruf,
              height: _jarakBaris,
              fontWeight: _bobotHuruf,
              color: _navy,
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _garisBawahDekor() => BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: _purple.withValues(alpha: 0.55),
            width: 1,
          ),
        ),
      );

  // Blok: beberapa baris yang di tengahnya ada kotak tulisan.
  // Tiap baris di data berisi [sel kanan, sel kiri].
  Widget _blokKotak(
    IqroHalaman d,
    IqroKotakTengah k,
    int sampai, {
    required bool garisBawah,
  }) {
    final dari = k.dariBaris;

    Widget sisi(int indeks) {
      return Column(
        children: [
          for (int r = dari; r <= sampai; r++)
            Expanded(
              child: Container(
                decoration: (d.tampilkanGaris && r < sampai)
                    ? _garisBawahDekor()
                    : null,
                child: _sel(
                  indeks < d.baris[r].length ? d.baris[r][indeks] : '',
                ),
              ),
            ),
        ],
      );
    }

    return Container(
      decoration: garisBawah ? _garisBawahDekor() : null,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          children: [
            Expanded(flex: 5, child: sisi(0)), // kanan
            Expanded(flex: 4, child: _kotak(k)), // tengah
            Expanded(flex: 5, child: sisi(1)), // kiri
          ],
        ),
      ),
    );
  }

  // Kotak peringatan di tengah
  Widget _kotak(IqroKotakTengah k) {
    final teksTebal = k.teksTebal;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Container(
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _latar,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _navy, width: 2),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                k.teks,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.45,
                  fontWeight: FontWeight.w700,
                  color: _navy,
                ),
              ),
              if (teksTebal.isNotEmpty)
                Text(
                  teksTebal,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.45,
                    fontWeight: FontWeight.w900,
                    color: _navy,
                  ),
                ),
            ],
          ),
        ),
      ),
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
      decoration: garisBawah ? _garisBawahDekor() : null,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < sel.length; i++) ...[
              if (adaGarisSebelum(i)) Container(width: 2, color: _purple),
              Expanded(child: _sel(sel[i])),
            ],
          ],
        ),
      ),
    );
  }
}