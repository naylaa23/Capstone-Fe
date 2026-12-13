import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro20Screen extends StatelessWidget {
  const Iqro20Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    // Kalimat di bagian atas kartu
    instruksi: 'Perhatikan terus\nPANJANG - PENDEKNYA',
    legend: [],
    // Tidak ada garis vertikal, hanya garis antar baris
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6},
    // Urutan tiap baris: kanan -> kiri.
    // Tiap baris: tiga kata, dipisah titik '·' di antaranya.
    baris: [
      ['مَفَازَهَا', '·', 'لَاصَبَا', '·', 'وَلَالَنَا'],
      ['اَقَامَهَا', '·', 'تَنَازَعَا', '·', 'طَعَامَهَا'],
      ['فَهَلَكَ', '·', 'لَبَعَثَ', '·', 'وَتَمَسَ'],
      ['فَقَتَلَا', '·', 'مَلَكَتَا', '·', 'نَصَحَكَا'],
      ['لَاخَكَ', '·', 'ظَهَرَهَا', '·', 'فَصَوَابَا'],
      ['لَحَرَامَ', '·', 'لَقَمَارَ', '·', 'فَتَيَاتَ'],
      ['مَاسَكَنَ', '·', 'لَاغَضَبَ', '·', 'يَاسَعَدَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 20,
      totalHalaman: 31,
      data: _data,
    );
  }
}