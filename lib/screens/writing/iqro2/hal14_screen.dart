import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro14Screen extends StatelessWidget {
  const Iqro14Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    // Tampil di paling atas kartu
    instruksi: 'Bila perlu boleh dikenalkan nama huruf ALIF',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},

    // Baris layar 1 dan 2 = b0 (k1..k9 berlanjut)
    // Baris layar 3 = b1, baris 4 = b2, dst.
    nomorBarisAudio: [0, 0, 1, 2, 3, 4, 5, 6],
    offsetBalokAudio: [0, 2, 0, 0, 0, 0, 0, 0],

    // Baris 0: sel ke-1 (kiri) adalah teks Latin
    selLatin: {
      0: {1},
    },
    ukuranFontBaris: {0: 30},

    // Tampil di paling bawah kartu
    instruksiBawah:
        'Mulai halaman yang ada "mad" ini, membacanya sebaiknya sudah mulai '
        'bersambung. Namun bila ada yang cenderung memanjangkan yang '
        'semestinya dibaca pendek, maka agar ditegur/diarahkan dengan: '
        '"Membacanya putus saja". Dan bila santri memanjangkan bacaan karena '
        'sambil berfikir huruf di depannya, maka harap dibaca putus pula. '
        'Terdiam sejenak tidak mengapa.',

    baris: [
      // 0: kanan = contoh bacaan, kiri = keterangan (teks Latin).
      ['بَا .... تَا ....', 'Bacalah Panjang\naa .... baa ....'],
      // 1: tujuh sel. Kanan -> kiri.
      ['مَا', 'هَا', 'ذَا', 'لَا', 'كَا', 'نَا', 'رَا'],
      // 2-7: empat sel per baris. Kanan -> kiri.
      ['بَات', 'تَاب', 'يَان', 'نَاي'],
      ['تَن', 'تَان', 'نَت', 'نَات'],
      ['يَب', 'يَاب', 'بَي', 'بَاي'],
      ['بَين', 'بَاين', 'يَان', 'بَاينَا'],
      ['عَبَد', 'عَابَد', 'عَبَاد', 'عَابَدَا'],
      ['رَحَم', 'رَاحَم', 'رَحَام', 'رَاحَمَا'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 14,
      totalHalaman: 31,
      data: _data,
    );
  }
}