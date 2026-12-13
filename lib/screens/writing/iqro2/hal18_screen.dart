import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro18Screen extends StatelessWidget {
  const Iqro18Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal, hanya garis antar baris
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},
    // Urutan tiap baris: kanan -> kiri.
    // Tiap baris: tiga kata, dipisah titik '·' di antaranya.
    baris: [
      ['هَالَكَ', '·', 'هَلَكَتَا', '·', 'فَهَلَكَ'],
      ['قَاتَلَ', '·', 'قَتَلَتَا', '·', 'فَقَتَلَا'],
      ['هَادَمَ', '·', 'هَدَمَتَا', '·', 'فَهَدَمَا'],
      ['صَارَعَ', '·', 'صَرَعَتَا', '·', 'فَصَرَعَا'],
      ['ضَارَبَ', '·', 'ضَرَبَتَا', '·', 'فَضَرَبَا'],
      ['هَاجَمَ', '·', 'هَجَمَتَا', '·', 'فَهَجَمَا'],
      ['قَاوَمَ', '·', 'قَوَمَتَا', '·', 'فَقَوَمَا'],
      ['رَاذَلَ', '·', 'رَذَلَتَا', '·', 'فَرَذَلَا'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 18,
      totalHalaman: 31,
      data: _data,
    );
  }
}