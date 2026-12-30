import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'iqro_halaman_screen.dart';

/// Kartu berbingkai ungu: instruksi, contoh, dan kotak bacaan.
/// [data] = null berarti isi halaman belum tersedia.
/// [tebal] = true memakai huruf tebal dan besar (dipakai Jilid 2).
/// [onTapBalok] dipanggil saat balok diketuk: (nomor baris, nomor balok).
/// [balokAktif] balok yang sedang aktif, ditandai kotak berwarna.
class IqroKartu extends StatelessWidget {
  final IqroHalaman? data;
  final bool tebal;
  final (int, int)? balokAktif;
  final void Function(int baris, int balok)? onTapBalok;

  const IqroKartu({
    super.key,
    required this.data,
    this.tebal = false,
    this.balokAktif,
    this.onTapBalok,
  });

  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _purple = Color(0xFF6C3FD6);

  /// Warna isi kotak balok yang aktif.
  static const Color _warnaAktif = Color(0x336C3FD6);

  // ---- SAKLAR PENOMORAN AUDIO ----

  /// true  = balok 1 adalah yang PALING KANAN (urutan baca Arab).
  /// false = balok 1 adalah yang PALING KIRI.
  static const bool _balokDimulaiDariKanan = true;

  /// Nomor baris tabel pertama pada nama file audio untuk halaman TANPA
  /// baris judul. b0 dipakai baris contoh di atas tabel.
  /// Halaman dengan baris judul (adaJudul): judul = b0 (satu balok utuh),
  /// baris tabel pertama = b1.
  static const int _nomorBarisPertama = 1;

  // ---- Angka yang boleh diutak-atik ----
  //
  // ATURAN: tinggi minimum baris harus lebih besar dari
  //   ukuran huruf x jarak baris + 2 x ruang atas-bawah
  //   Normal (Jilid 1): 36 x 1.5 + 2 x 10 = 74  -> minimum 76
  //   Tebal  (Jilid 2): 44 x 1.5 + 2 x 10 = 86  -> minimum 88

  double get _tinggiMinBaris => tebal ? 88 : 76;
  double get _ukuranHuruf => tebal ? 44 : 36;
  double get _jarakBaris => 1.5;
  double get _ruangAtasBawah => 10;
  FontWeight get _bobotHuruf => tebal ? FontWeight.w700 : FontWeight.w400;
  Color get _latar => tebal ? const Color(0xFFFFFDF3) : Colors.white;

  bool _aktif(int baris, int balok) =>
      balokAktif != null &&
      balokAktif!.$1 == baris &&
      balokAktif!.$2 == balok;

  /// Sel yang isinya hanya titik pemisah (tidak punya suara).
  bool _titik(String s) {
    final t = s.trim();
    return t.isNotEmpty &&
        t.replaceAll('·', '').replaceAll('•', '').trim().isEmpty;
  }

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

        // Baris contoh (legend)
        if (adaLegend) ...[
          _legend(d),
          const Divider(height: 1, thickness: 1.5, color: _purple),
        ],

        // Kotak bacaan
        Expanded(child: _kotakBacaan(d)),
      ],
    );
  }

  // Baris legend: satu balok utuh, atau satu balok per item.
  Widget _legend(IqroHalaman d) {
    // Tiap item = satu balok, urutan kanan ke kiri
    if (d.legendPerBalok) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox(
          height: _tinggiMinBaris,
          child: Row(
            children: [
              for (int i = 0; i < d.legend.length; i++)
                Expanded(
                  child: _balok(
                    nomorBaris: d.nomorBarisLegend,
                    balok: i + 1,
                    isi: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          d.legend[i].trim(),
                          style: GoogleFonts.amiri(
                            fontSize: 34,
                            height: 1.5,
                            fontWeight: _bobotHuruf,
                            color: _navy,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    // Satu balok utuh. Nomor -1 = file satu halaman (contoh: h17.mp3).
    return _balok(
      nomorBaris: d.legendAudioHalaman ? -1 : d.nomorBarisLegend,
      balok: 1,
      isi: Padding(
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
    );
  }

  // Nomor baris audio untuk baris layar ke-r (pemetaan khusus kalau ada,
  // kalau tidak dihitung otomatis).
  int _nomorAudio(IqroHalaman d, int r) {
    if (d.nomorBarisAudio != null && r < d.nomorBarisAudio!.length) {
      return d.nomorBarisAudio![r];
    }
    return d.adaJudul ? r : r + _nomorBarisPertama;
  }

  int _offsetAudio(IqroHalaman d, int r) {
    if (d.offsetBalokAudio != null && r < d.offsetBalokAudio!.length) {
      return d.offsetBalokAudio![r];
    }
    return 0;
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
        final barisJudul = d.adaJudul && r == 0;

        item.add((
          _baris(
            d.baris[r],
            nomorBaris: _nomorAudio(d, r),
            offsetBalok: _offsetAudio(d, r),
            // Baris judul = satu balok utuh
            satuBalok: barisJudul,
            garisBawah: d.tampilkanGaris && r < d.baris.length - 1,
            pakaiPembagi: d.tampilkanGaris &&
                !barisJudul &&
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

        if (muat) {
          return Column(
            children: [
              for (final e in item) Expanded(flex: e.$2, child: e.$1),
            ],
          );
        }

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
  // Tiap sel kanan/kiri adalah satu balok yang bisa diketuk.
  Widget _blokKotak(
    IqroHalaman d,
    IqroKotakTengah k,
    int sampai, {
    required bool garisBawah,
  }) {
    final dari = k.dariBaris;

    // indeks 0 = sel kanan, indeks 1 = sel kiri
    Widget sisi(int indeks) {
      return Column(
        children: [
          for (int r = dari; r <= sampai; r++)
            Expanded(
              child: Container(
                decoration: (d.tampilkanGaris && r < sampai)
                    ? _garisBawahDekor()
                    : null,
                child: indeks < d.baris[r].length
                    ? _balok(
                        nomorBaris: _nomorAudio(d, r),
                        balok: (_balokDimulaiDariKanan
                                ? indeks + 1
                                : 2 - indeks) +
                            _offsetAudio(d, r),
                        isi: _sel(d.baris[r][indeks]),
                      )
                    : _sel(''),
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
            Expanded(flex: 5, child: sisi(0)),
            Expanded(flex: 4, child: _kotak(k)),
            Expanded(flex: 5, child: sisi(1)),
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

  // Membungkus satu balok supaya bisa diketuk. Saat aktif: kotak ungu
  // bergaris tepi.
  Widget _balok({
    required int nomorBaris,
    required int balok,
    required Widget isi,
  }) {
    final aktif = _aktif(nomorBaris, balok);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTapBalok == null ? null : () => onTapBalok!(nomorBaris, balok),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: aktif ? _warnaAktif : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: aktif ? _purple : Colors.transparent,
            width: 2,
          ),
        ),
        child: isi,
      ),
    );
  }

  // Satu baris bacaan. RTL: sel pertama ada di paling kanan.
  // [satuBalok] = true: seluruh baris menjadi satu balok (balok 1).
  // [offsetBalok] = tambahan nomor balok (baris yang berbagi nomor audio).
  Widget _baris(
    List<String> sel, {
    required int nomorBaris,
    required int offsetBalok,
    required bool satuBalok,
    required bool garisBawah,
    required bool pakaiPembagi,
    required int? hurufPerBalok,
  }) {
    // Baris judul: semua sel digabung menjadi satu balok utuh.
    if (satuBalok) {
      return Container(
        decoration: garisBawah ? _garisBawahDekor() : null,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: _balok(
            nomorBaris: nomorBaris,
            balok: 1 + offsetBalok,
            isi: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final s in sel) Expanded(child: _sel(s)),
              ],
            ),
          ),
        ),
      );
    }

    final setengah = sel.length ~/ 2;

    // Apakah ada garis vertikal sebelum sel ke-i?
    bool adaGarisSebelum(int i) {
      if (!pakaiPembagi || i == 0) return false;
      if (hurufPerBalok != null) return i % hurufPerBalok == 0;
      return i == setengah;
    }

    // Nomor balok dihitung dari KANAN (mulai 1). 0 = titik pemisah.
    int balokDariKanan(int i) {
      if (_titik(sel[i])) return 0;
      if (pakaiPembagi) {
        if (sel.length < 2) return 1;
        if (hurufPerBalok != null) return i ~/ hurufPerBalok + 1;
        return i < setengah ? 1 : 2;
      }
      // Tanpa garis vertikal: tiap sel (selain titik) = satu balok
      var n = 0;
      for (int j = 0; j <= i; j++) {
        if (!_titik(sel[j])) n++;
      }
      return n;
    }

    // Jumlah balok di baris ini (titik pemisah tidak dihitung).
    int jumlahBalok() {
      if (pakaiPembagi) {
        if (sel.length < 2) return 1;
        if (hurufPerBalok != null) return (sel.length / hurufPerBalok).ceil();
        return 2;
      }
      return sel.where((s) => !_titik(s)).length;
    }

    // Nomor balok sesuai saklar arah penomoran.
    int balokDari(int i) {
      final n = balokDariKanan(i);
      if (n == 0 || _balokDimulaiDariKanan) return n;
      return jumlahBalok() - n + 1;
    }

    // Sel-sel yang satu balok digabung supaya kotak aktifnya satu utuh.
    final segmen = <Widget>[];
    int mulai = 0;
    while (mulai < sel.length) {
      final nomor = balokDari(mulai);
      int akhir = mulai + 1;
      if (nomor != 0) {
        while (akhir < sel.length &&
            balokDari(akhir) == nomor &&
            !adaGarisSebelum(akhir)) {
          akhir++;
        }
      }

      if (adaGarisSebelum(mulai)) {
        segmen.add(Container(width: 2, color: _purple));
      }

      final isi = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int s = mulai; s < akhir; s++) Expanded(child: _sel(sel[s])),
        ],
      );

      segmen.add(
        Expanded(
          flex: akhir - mulai,
          child: nomor == 0
              ? isi
              : _balok(
                  nomorBaris: nomorBaris,
                  balok: nomor + offsetBalok,
                  isi: isi,
                ),
        ),
      );

      mulai = akhir;
    }

    return Container(
      decoration: garisBawah ? _garisBawahDekor() : null,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: segmen,
        ),
      ),
    );
  }
}