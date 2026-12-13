import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro2Screen extends StatelessWidget {
  const Iqro2Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},
    baris: [
      // 0: dua kelompok. Kelompok pertama ada di paling kanan.
      ['نَ =  نَـ...', 'نَ بَ = نَبَ'],
      // 1-7: dua kata, titik pemisah '·', lalu dua kata lagi.
      // Dibaca dari kanan ke kiri.
      ['نَنَنَ', 'نَتَنَ', '·', 'نَبَبَ', 'بَنَنَ'],
      ['نَبَتَ', 'بَنَتَ', '·', 'تَبَنَ', 'نَتَبَ'],
      ['رَبَنَ', 'بَنَرَ', '·', 'بَذَنَ', 'نَبَذَ'],
      ['بَدَرَ', 'نَذَرَ', '·', 'ذَنَبَ', 'وَنَذَ'],
      ['ذَرَحَ', 'نَزَعَ', '·', 'نَ بَ آ', 'نَبَأً'],
      ['ثَبَتَ', 'تَثَبَ', '·', 'وَنَأً', 'نَوفَ'],
      ['بَدَنَ', 'دَنَتَ', '·', 'وَنَنَ', 'نَوَنَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 2,
      totalHalaman: 31,
      data: _data,
    );
  }
}