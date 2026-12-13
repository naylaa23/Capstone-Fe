import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro17Screen extends StatelessWidget {
  const Iqro17Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: 'Disiplin PANJANG PENDEK adalah\n'
        'MUTLAK dan PASTI\n'
        'Maka ........ hati-hatilah !',
    // Satu string saja supaya urutannya otomatis benar (kanan ke kiri):
    // ث paling kanan, ض paling kiri.
    legend: ['ثَ شَ ضَ اَع اَح هَ قَ خَ غَ ذَ ظَ'],
    // Tidak ada garis vertikal, hanya garis antar baris
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5},
    // Urutan tiap baris: kanan -> kiri
    baris: [
      ['عَقَدَا', 'كَسَبَا', 'خَتَمَا', 'صَمَدَا'],
      ['بَعَثَا', 'غَفَلَا', 'خَلَفَا', 'جَبَلَا'],
      ['خَاطَبَا', 'مَالَهَا', 'بَايَنَا', 'كَاسَبَا'],
      ['خَالَطَ', 'عَاظَمَا', 'نَاشَرَا', 'عَارَضَا'],
      // 4-5: tiga sel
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