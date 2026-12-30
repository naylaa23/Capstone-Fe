import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro17Screen extends StatelessWidget {
  const Iqro17Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: 'Disiplin PANJANG PENDEK adalah\n'
        'MUTLAK dan PASTI\n'
        'Maka ........ hati-hatilah !',
    // Satu blok utuh, audio = h17_b1_k1.mp3 (12 detik)
    legend: [' ثَ شَ اَعَ اَحَ هَ قَ خَ غَ ذَ ظَ ضَ '],
    nomorBarisLegend: 1,
    // Tidak ada garis vertikal, hanya garis antar baris
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5},

    // Baris 2 = b2, baris 3 = b3, dst.
    nomorBarisAudio: [2, 3, 4, 5, 6, 7],
    offsetBalokAudio: [0, 0, 0, 0, 0, 0],

    baris: [
      ['عَقَدَا', 'كَسَبَا', 'خَتَمَا', 'صَمَدَا'],
      ['بَعَثَا', 'غَفَلَا', 'خَلَفَا', 'جَبَلَا'],
      ['خَاطَبَا', 'مَالَهَا', 'بَايَنَا', 'كَاسَبَا'],
      ['خَالَطَ', 'عَاظَمَا', 'نَاشَرَا', 'عَارَضَا'],
      ['لَاعَزَ', 'لَاشَرَ', 'لَامَنَ'],
      ['صَدَقَاتَكَ', 'اَمَانَتَهَا', 'فَامَاتَهَا'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 17,
      totalHalaman: 31,
      data: _data,
    );
  }
}