import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro19Screen extends StatelessWidget {
  const Iqro19Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal, hanya garis antar baris
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},

    // Baris layar 1 = b0, baris 2 = b1, ... baris 8 = b7
    nomorBarisAudio: [0, 1, 2, 3, 4, 5, 6, 7],
    offsetBalokAudio: [0, 0, 0, 0, 0, 0, 0, 0],

    // Urutan tiap baris: kanan -> kiri
    baris: [
      // 0: baris contoh di atas (satu sel)
      ['نَ جَ حَ = نَجَحَ'],
      // 1-6: empat kata per baris
      ['عَجَلَ', 'سَخَرَ', 'لَحَدَ', 'فَتَحَ'],
      ['لَحَمَ', 'نَقَصَ', 'مَطَرَ', 'حَضَرَ'],
      ['مَعَهَا', 'فَمَتَا', 'وَعَفَا', 'تَخَذَا'],
      ['اَجَلَ', 'سَلَفَ', 'اَبَدَ', 'نَجَسَ'],
      ['مَقَامَ', 'زَكَأً', 'مَتَاعَ', 'بَنَانَ'],
      ['حَمَلَ', 'فَلَحَ', 'غَلَبَ', 'شَجَرَ'],
      // 7: tiga sel
      ['لَاخَذَ', 'مَلَكَتَا', 'لَاصَبَا'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 19,
      totalHalaman: 31,
      data: _data,
    );
  }
}