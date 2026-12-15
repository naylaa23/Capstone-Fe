import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro2Screen extends StatelessWidget {
  const Iqro2Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: 'BACAAN LANGSUNG A - BA-TA Dst. DENGAN SUARA PENDEK-PENDEK',
    // Legenda di desain, dibaca dari kanan: Ba Ta
    legend: ['تَ','بَ', ],
    baris: [
      // Semua baris dibaca dari kanan ke kiri (sel pertama = paling kanan).
      ['اَ', 'تَ', 'بَ', 'تَ', 'بَ', 'اَ'],
      ['تَ', 'اَ', 'بَ', 'اَ', 'بَ', 'تَ'],
      ['بَ', 'تَ', 'اَ', 'اَ', 'تَ', 'بَ'],
      ['تَ', 'اَ', 'تَ', 'بَ', 'اَ', 'تَ'],
      ['اَ', 'تَ', 'بَ', 'تَ', 'تَ', 'اَ'],
      ['اَ', 'بَ', 'تَ', 'اَ', 'بَ', 'تَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 2, data: _data);
  }
}