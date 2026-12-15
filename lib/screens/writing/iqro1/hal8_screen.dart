import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro8Screen extends StatelessWidget {
  const Iqro8Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    adaJudul: true, // baris pertama = judul (satu balok utuh, audio b0_k1)
    barisTanpaPembagi: {7}, // baris ke-7 (paling bawah) tanpa garis tengah
    baris: [
      // Baris judul (urutan baca dari kanan: dal, dzal)
      ['دَ', 'ذَ'],
      // Baris isi: dibaca dari kanan ke kiri
      ['دَ', 'اَ', 'ذَ', 'خَ', 'دَ', 'ذَ'],
      ['اَ', 'حَ', 'دَ', 'جَ', 'حَ', 'ذَ'],
      ['خَ', 'تَ', 'دَ', 'ثَ', 'اَ', 'ذَ'],
      ['جَ', 'حَ', 'خَ', 'ذَ', 'بَ', 'حَ'],
      ['حَ', 'دَ', 'ثَ', 'اَ', 'خَ', 'ذَ'],
      ['دَ', 'اَ', 'ذَ', 'خَ', 'دَ', 'ذَ'],
      // 7: satu sel = satu balok utuh (audio h8_b7_k1).
      // Spasi di antara huruf mengatur jarak antar huruf.
      ['اَ  بَ  تَ  ثَ  جَ  حَ  ذَ  دَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 8, data: _data);
  }
}