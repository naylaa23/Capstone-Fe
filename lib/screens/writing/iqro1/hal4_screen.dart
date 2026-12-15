import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro4Screen extends StatelessWidget {
  const Iqro4Screen({super.key});

  // Sel pertama tiap baris = paling kanan (urutan baca Arab).
  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Baris pertama = judul (satu balok utuh, audio b0_k1)
    adaJudul: true,
    // Baris terakhir (indeks 7) tidak punya garis vertikal di tengah
    barisTanpaPembagi: {7},
    baris: [
      // 0: judul
      ['جَ'],
      // 1-6: enam sel, garis vertikal di tengah
      ['اَ', 'جَ', 'جَ', 'ثَ', 'اَ', 'جَ'],
      ['اَ', 'تَ', 'جَ', 'ثَ', 'بَ', 'جَ'],
      ['بَ', 'جَ', 'ثَ', 'ثَ', 'اَ', 'جَ'],
      ['جَ', 'اَ', 'بَ', 'جَ', 'اَ', 'ثَ'],
      ['تَ', 'اَ', 'جَ', 'ثَ', 'جَ', 'جَ'],
      ['جَ', 'اَ', 'جَ', 'جَ', 'ثَ', 'ثَ'],
      // 7: satu sel = satu balok utuh (audio h4_b7_k1).
      // Spasi di antara huruf mengatur jarak; spasi di akhir menggeser
      // huruf sedikit ke kanan, seperti di desain.
      ['اَ   بَ   تَ   ثَ   جَ      '],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 4, data: _data);
  }
}