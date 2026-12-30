import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro7Screen extends StatelessWidget {
  const Iqro7Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    adaJudul: true, // baris pertama = judul, tanpa garis tengah
    barisTanpaPembagi: {7}, // baris ke-7 (paling bawah) tanpa garis tengah

    // Baris layar 1 (judul) = b1
    // Baris layar 2 = b1 juga
    // Baris layar 3 = b2, baris 4 = b3, dst.
    nomorBarisAudio: [1, 1, 2, 3, 4, 5, 6, 7],
    offsetBalokAudio: [0, 0, 0, 0, 0, 0, 0, 0],

    baris: [
      // Baris judul
      ['دَ'],
      // Baris isi: dibaca dari kanan ke kiri
      ['خَ', 'دَ', 'دَ', 'حَ', 'دَ', 'خَ'],
      ['حَ', 'دَ', 'ثَ', 'جَ', 'حَ', 'دَ'],
      ['خَ', 'تَ', 'دَ', 'حَ', 'جَ', 'دَ'],
      ['ثَ', 'بَ', 'دَ', 'جَ', 'حَ', 'خَ'],
      ['حَ', 'بَ', 'دَ', 'جَ', 'دَ', 'جَ'],
      ['حَ', 'جَ', 'تَ', 'خَ', 'دَ', 'دَ'],
      // Deretan huruf berurutan: SATU sel = satu blok
      ['اَ بَ تَ ثَ جَ حَ خَ دَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 7, data: _data);
  }
}