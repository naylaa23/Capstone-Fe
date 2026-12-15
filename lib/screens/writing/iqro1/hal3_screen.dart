import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro3Screen extends StatelessWidget {
  const Iqro3Screen({super.key});

  // Sel pertama tiap baris = paling kanan (urutan baca Arab).
  static const _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Baris pertama = judul (satu balok utuh, audio b0_k1)
    adaJudul: true,
    // Baris terakhir (indeks 7) tidak punya garis vertikal di tengah
    barisTanpaPembagi: {7},
    baris: [
      // 0: judul
      ['بَ', 'تَ', 'ثَ'],
      // 1-6: enam sel, garis vertikal di tengah
      ['ثَ', 'اَ', 'بَ', 'ثَ', 'بَ', 'تَ'],
      ['بَ', 'تَ', 'تَ', 'بَ', 'اَ', 'ثَ'],
      ['اَ', 'تَ', 'بَ', 'ثَ', 'بَ', 'ثَ'],
      ['تَ', 'بَ', 'تَ', 'اَ', 'ثَ', 'ثَ'],
      ['تَ', 'تَ', 'اَ', 'بَ', 'ثَ', 'ثَ'],
      ['ثَ', 'بَ', 'تَ', 'بَ', 'تَ', 'ثَ'],
      // 7: satu blok utuh berisi delapan huruf (dipisah spasi, dibaca terpisah)
      ['اَ بَ تَ ثَ اَ بَ تَ ثَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 3, data: _data);
  }
}