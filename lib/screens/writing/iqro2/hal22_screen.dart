import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro22Screen extends StatelessWidget {
  const Iqro22Screen({super.key});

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
      // 0: contoh di kanan, keterangan di kiri
      ['سَجَا = سَجٰى', 'Dianggap tidak ada = ى'],
      // 1-6: empat kata per baris
      ['وَاتٰى', 'فَاٰوٰى', 'يَتَامٰى', 'فَنَادٰى'],
      ['فَهَدٰى', 'وَعَصٰى', 'لَعَلٰى', 'فَقَضٰى'],
      ['مَعَاشَا', 'خَطَايَا', 'ثَلٰثَا', 'دَحٰهَا'],
      ['خَالَطَا', 'صَوَابَ', 'ضَالَلَ', 'سَرَابَ'],
      ['أَخَذَ', 'وَعَاظَ', 'غَمَامَ', 'شَهَادَ'],
      ['جَهَالَا', 'تَعَالٰى', 'عَجَابَا', 'نَصَارٰى'],
      // 7: satu sel dengan titik pemisah
      ['ثَمَرَاتَ ', '•', ' مَاعَرَفَا ', '•', ' وَبَصَلَهَا'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 22,
      totalHalaman: 31,
      data: _data,
    );
  }
}