import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro24Screen extends StatelessWidget {
  const Iqro24Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal, hanya garis antar baris
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},

    // Baris layar 1 = b0, baris 2 = b1, ... baris 8 = b7
    nomorBarisAudio: [0, 1, 2, 3, 4, 5, 6, 7],
    offsetBalokAudio: [0, 0, 0, 0, 0, 0, 0, 0],

    // Urutan tiap baris: kanan -> kiri.
    // Tiap baris: tiga kata, dipisah titik '·' di antaranya.
    baris: [
      // 0: baris contoh di atas (satu sel)
      ['لَمَا  =  لَمَا'],
      // 1-7: tiga kata per baris, dipisah titik
      ['وَمَانَهَا', '·', 'وَلَمَكَ', '·', 'فَجَزَهَا'],
      ['ضَرَبَتَا', '·', 'فَحَفَظَ', '·', 'جَمَعَمَا'],
      ['سَقٰى لَهَا', '·', 'وَلَمَقَ', '·', 'فَافَلَا'],
      ['فَرَاشَهَا', '·', 'وَلَمَطَ', '·', 'لَطَلَعَا'],
      ['تَنَازَعَا', '·', 'فَخَفَفَ', '·', 'نَذَرَكَا'],
      ['وَمَابَنٰى', '·', 'وَلَمَحَ', '·', 'ذَنَبَهَا'],
      ['وَثَاقَهَا', '·', 'وَشَفَقَ', '·', 'نَبَذَهَا'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 24,
      totalHalaman: 31,
      data: _data,
    );
  }
}