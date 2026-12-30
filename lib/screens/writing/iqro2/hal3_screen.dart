import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro3Screen extends StatelessWidget {
  const Iqro3Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},
    nomorBarisAudio: [0, 1, 2, 3, 4, 5, 6, 7],
    baris: [
      // 0: dua kelompok. Kelompok pertama ada di paling kanan.
      ['يَ = يَـ...', 'يَ تَ = يَتَ'],
      // 1-6: dua kata, titik pemisah '·', lalu dua kata lagi.
      // Dibaca dari kanan ke kiri.
      ['رَبَيَ', 'يَبَرَ', '·', 'رَنَيَ', 'يَنَرَ'],
      ['بَيَنَ', 'نَبَيَ', '·', 'يَدَنَ', 'دَنَيَ'],
      ['ذَهَبَ', 'نَزَلَ', '·', 'نَذَرَ', 'يَدَيَ'],
      ['اَزَغَ', 'بَتَرَ', '·', 'زَيَنَ', 'زَنَيَ'],
      ['اَثَتَ', 'ثَنَأً', '·', 'يَابَ', 'اَيَتَ'],
      ['رَزَقَ', 'نَظَرَ', '·', 'اَتَيَ', 'وَنَدَ'],
      // 7: baris latihan (di desain diberi kotak bergaris)
      ['يَيَيَ', 'نَ مَ', 'سَ يَ', 'يَنَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 3,
      totalHalaman: 31,
      data: _data,
    );
  }
}