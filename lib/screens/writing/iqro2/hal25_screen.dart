import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro25Screen extends StatelessWidget {
  const Iqro25Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal, hanya garis antar baris
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},
    // Urutan tiap baris: kanan -> kiri.
    // Tiap baris: tiga kata, dipisah titik '·' di antaranya.
    baris: [
      ['لَمَسَ', '·', 'جَعَالَ', '·', 'نَبَاتَا'],
      ['غَفَرَ', '·', 'نَهَارَ', '·', 'مَعَاشَا'],
      ['لَمَطَ', '·', 'حَكَمَا', '·', 'رَصَادَ'],
      ['لَبَثَ', '·', 'أَصَابَ', '·', 'غَسَاقَا'],
      ['نَظَرَ', '·', 'خَطَايَ', '·', 'مَابَا'],
      ['لَمَزَ', '·', 'اَتَكَ', '·', 'شَوَابَا'],
      ['مَلَكَ', '·', 'قَبَاضَ', '·', 'هَدَنَا'],
      ['قَدَرَ', '·', 'وَمَالَ', '·', 'عَذَابَا'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 25,
      totalHalaman: 31,
      data: _data,
    );
  }
}