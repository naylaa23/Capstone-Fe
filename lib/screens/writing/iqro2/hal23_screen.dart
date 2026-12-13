import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro23Screen extends StatelessWidget {
  const Iqro23Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal, hanya garis antar baris
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},
    // Urutan tiap baris: kanan -> kiri.
    // Tiap baris: tiga kata, dipisah titik '·' di antaranya.
    baris: [
      ['رَمَيَ', 'رَمَيَا', '·', 'رَامَيَ', 'رَمَايَا'],
      ['بَاعَ', 'بَيَعَا', '·', 'بَايَعَ', 'بَيَاعَا'],
      ['قَامَ', 'قَوَمَا', '·', 'قَاوَمَ', 'قَوَامَا'],
      ['دَامَ', 'دَوَمَا', '·', 'دَاوَمَ', 'دَوَامَا'],
      ['عَانَ', 'عَنَيَا', '·', 'عَانَيَ', 'عَنَايَا'],
      ['زَادَ', 'زَدَيَا', '·', 'زَادَيَ', 'زَدَايَا'],
      ['حَالَ', 'حَلَوَا', '·', 'حَالَوَ', 'حَلَاوَا'],
      ['قَالَ', 'قَلَوَا', '·', 'قَالَوَ', 'قَلَاوَا'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 23,
      totalHalaman: 31,
      data: _data,
    );
  }
}