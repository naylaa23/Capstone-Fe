import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro10Screen extends StatelessWidget {
  const Iqro10Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    adaJudul: true, // baris pertama = judul, tanpa garis tengah
    barisTanpaPembagi: {7}, // baris ke-10 (paling bawah) tanpa garis tengah
    baris: [
      // Baris judul (urutan baca dari kanan: ra, za)
      ['رَ زَ'],
      // Baris isi: dibaca dari kanan ke kiri
      ['رَ', 'اَ', 'زَ', 'ذَ', 'رَ', 'زَ'],
      ['زَ', 'دَ', 'رَ', 'زَ', 'خَ', 'ذَ'],
      ['زَ', 'حَ', 'دَ', 'ثَ', 'رَ', 'زَ'],
      ['خَ', 'رَ', 'جَ', 'تَ', 'زَ', 'دَ'],
      ['بَ', 'زَ', 'رَ', 'ثَ', 'حَ', 'ذَ'],
      ['جَ', 'اَ', 'خَ', 'زَ', 'اَ', 'زَ'],
      ['اَ  بَ  تَ  ثَ  جَ  حَ  خَ  دَ  ذَ  رَ  زَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 10, data: _data);
  }
}