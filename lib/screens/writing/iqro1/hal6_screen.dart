import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro6Screen extends StatelessWidget {
  const Iqro6Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    adaJudul: true, // baris pertama = judul (satu balok utuh, audio b0_k1)
    barisTanpaPembagi: {7}, // baris ke-7 (paling bawah) tanpa garis tengah
    baris: [
      // Baris judul (urutan baca dari kanan: ja, ha, kha)
      ['جَ', 'حَ', 'خَ'],
      // Baris isi: dibaca dari kanan ke kiri
      ['حَ', 'اَ', 'خَ', 'جَ', 'اَ', 'خَ'],
      ['ثَ', 'اَ', 'خَ', 'خَ', 'تَ', 'جَ'],
      ['بَ', 'اَ', 'خَ', 'تَ', 'حَ', 'ثَ'],
      ['جَ', 'اَ', 'حَ', 'بَ', 'حَ', 'ثَ'],
      ['تَ', 'اَ', 'خَ', 'جَ', 'حَ', 'ثَ'],
      ['اَ', 'خَ', 'خَ', 'جَ', 'حَ', 'خَ'],
      // 7: satu sel = satu balok utuh (audio h6_b7_k1).
      // Spasi di antara huruf mengatur jarak antar huruf.
      [' اَ  بَ  تَ  ثَ  جَ  حَ  خَ '],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 6, data: _data);
  }
}