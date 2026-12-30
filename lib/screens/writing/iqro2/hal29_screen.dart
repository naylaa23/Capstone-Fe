import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro29Screen extends StatelessWidget {
  const Iqro29Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    // Kalimat di bagian atas kartu
    instruksi: 'JELAS BEDAKAN\nBunyi Huruf dan Panjang Pendeknya',
    legend: [],
    // Tidak ada garis vertikal, hanya garis antar baris
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6},
    // Urutan tiap baris: kanan -> kiri
    baris: [
      // 0-4: empat kata per baris
      ['ثَاشَ', 'سَاشَ', 'سَاثَ', 'صَاثَ'],
      ['شَأَ', 'اَهَ', 'اَعَ', 'حَاهَ'],
      ['قَاخَ', 'خَاغَ', 'كَاقَ', 'تَاطَ'],
      ['يَازَ', 'زَاجَ', 'زَاذَ', 'ذَاظَ'],
      ['ظَاضَ', 'ضَاظَ', 'ظَظَضَ', 'ظَاضَ'],
      // 5: delapan balok (tiap kata satu balok), titik tanpa suara
      ['اَ', 'عَا', 'هَا', 'حَا', 'خَا', 'قَا', 'غَا', '•', 'غٰى'],
      // 6: lima balok (tiap kata satu balok), titik tanpa suara
      ['بَهَسَ', 'سَمَ', 'سَجَ', '•', 'مَكَ', 'صَبَارَا'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 29,
      totalHalaman: 31,
      data: _data,
    );
  }
}