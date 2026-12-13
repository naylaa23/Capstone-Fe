import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro26Screen extends StatelessWidget {
  const Iqro26Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal, hanya garis antar baris
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},
    // Urutan tiap baris: kanan -> kiri.
    // Tiap baris: tiga kata, dipisah titik '·' di antaranya.
    baris: [
      ['يَدٰهَا', '·', 'شَهَادَتَا', '·', 'فَتَعَالٰى'],
      ['لَمَاطَا', '·', 'لَفَارَغَا', '·', 'وَمَتَاعَا'],
      ['اِثَاتَا', '·', 'لَاذَنَ', '·', 'فَمَقَامَا'],
      ['لَكَانَا', '·', 'حَيَوَتَهَا', '·', 'لَاعَازَا'],
      ['لَمَاقَا', '·', 'وَاثَرَا', '·', 'فَصَوَابَا'],
      ['فَنَادٰى', '·', 'طَهَارَهَا', '·', 'وَكَظَامَا'],
      ['وَكَانَا', '·', 'زَكَتَهَا', '·', 'لَيَدٰهَا'],
      ['نَحَافَا', '·', 'لَاشَرَ', '·', 'لَضَلَلَا'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 26,
      totalHalaman: 31,
      data: _data,
    );
  }
}