import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro28Screen extends StatelessWidget {
  const Iqro28Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Wajib true: halaman ini tidak punya baris contoh (legend), jadi
    // baris pertama = b0 pada nama file audio (h28_b0_k1.mp3).
    adaJudul: true,
    // Garis vertikal setiap 3 huruf = 3 balok
    hurufPerBalok: 3,
    // Baris 0 dan 1 (persamaan huruf) tanpa garis vertikal
    barisTanpaPembagi: {0, 1},
    baris: [
      // 0: satu blok (audio b0_k1)
      ['اَ  =  أَ  =  ءَ'],
      // 1: dua blok, sel pertama = kanan (audio b1_k1 dan b1_k2)
      ['رَ  =  رَ', 'مَ  =  مَ'],
      // 2-7: 3 balok x 3 huruf, dibaca dari kanan ke kiri:
      // balok kanan (k1), tengah (k2), kiri (k3).
      ['بَ', 'رَ', 'اَ', 'بَ', 'رَ', 'رَ', 'قَ', 'رَ', 'أَ'],
      ['اَ', 'مَ', 'مَ', 'جَ', 'زَ', 'أَ', 'سَ', 'ءَ', 'لَ'],
      ['رَ', 'رَ', 'قَ', 'مَ', 'دَ', 'حَ', 'غَ', 'مَ', 'مَ'],
      ['لَ', 'ءَ', 'كَ', 'مَ', 'شَ', 'ءَ', 'مَ', 'دَ', 'مَ'],
      // 6-7: tiap balok 2 huruf, sel ketiga dikosongkan supaya garis sejajar
      ['سَ', 'يَ', '', 'جَ', 'كَ', '', 'كَ', 'يَ', ''],
      ['قَ', 'تَ', '', 'لَ', 'مَ', '', 'سَ', 'نَ', ''],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 28, data: _data);
  }
}