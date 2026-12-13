import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro28Screen extends StatelessWidget {
  const Iqro28Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal, hanya garis antar baris
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},
    // Urutan tiap baris: kanan -> kiri.
    // Tiap baris: tiga kata, dipisah titik '·' di antaranya.
    baris: [
      ['لَاٰذَبَ', '·', 'وَلَمَرَ', '·', 'وَسَقٰهَا'],
      ['وَنَاظَرَ', '·', 'فَحَدَثَ', '·', 'لَشَرَابَا'],
      ['بَنَانَكَ', '·', 'لَفَسَقَ', '·', 'وَضَلَلَا'],
      ['وَحَافَظَ', '·', 'فَحَضَرَ', '·', 'فَخَسَارَا'],
      ['لَذَكَرَ', '·', 'لَمَعَكَ', '·', 'وَنَصَارَا'],
      ['وَأٰخَرَ', '·', 'فَغَفَرَ', '·', 'فَلَزَادَ'],
      ['أَمَامَكَ', '·', 'وَنَبَذَ', '·', 'لَخَطَايَا'],
      ['تَدَرَكَا', '·', 'يَظَهَرَ', '·', 'لَازَاغَا'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 28,
      totalHalaman: 31,
      data: _data,
    );
  }
}