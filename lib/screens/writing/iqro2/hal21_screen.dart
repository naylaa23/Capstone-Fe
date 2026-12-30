import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro21Screen extends StatelessWidget {
  const Iqro21Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal, hanya garis antar baris
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},

    // Baris layar 1 = b0 (k1, k2), baris 2 = b1, ... baris 8 = b7
    nomorBarisAudio: [0, 1, 2, 3, 4, 5, 6, 7],
    offsetBalokAudio: [0, 0, 0, 0, 0, 0, 0, 0],

    // Urutan tiap baris: kanan -> kiri
    baris: [
      // 0: dua contoh di atas (kanan dan kiri)
      ['ـٰ = ـَا', 'بٰ = بَا'],
      // 1-6: empat kata per baris
      ['اٰدَمَ', 'اٰمَنَ', 'وَهٰذَا', 'بَنٰهَا'],
      ['وَذٰلِكَ', 'نَاعَمَ', 'غَسَالَ', 'اَيَتَ'],
      ['نَابَتَ', 'جَاوَزَ', 'كَسَبَا', 'فَارَضَ'],
      ['جَامَعَ', 'خَاطَبَ', 'وَكَانَا', 'تَلٰهَا'],
      ['يَدَانَا', 'شَرَابَا', 'طَحٰهَا', 'بَنٰهَا'],
      ['وَذَاتَ', 'مَقَامَ', 'اَلَافَ', 'مَابَ'],
      // 7: satu sel, dua titik pemisah di dalam satu sel
      ['سَمٰوَاتَ  •  وَخَطَأً  •  صَلَاتَهَا'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 21,
      totalHalaman: 31,
      data: _data,
    );
  }
}