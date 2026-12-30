import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro1Screen extends StatelessWidget {
  const Iqro1Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi:
        'Bacaan langsung A - Ba dst. Tidak perlu diurai/dieja. '
        'Bacalah dengan suara pendek.',
    // Legenda di desain, dibaca dari kanan: A = A A Ba
    legend: ['بَ', 'اَ', 'اَ', '=', 'أ'],
    // Nomor baris dimulai dari 0. Baris paling bawah (nomor 5) dijadikan
    // satu baris utuh, tanpa garis tengah.
    barisTanpaPembagi: {5},
    baris: [
      // Semua baris dibaca dari kanan ke kiri (sel pertama = paling kanan).
      ['بَ', 'اَ', 'بَ', 'اَ', 'بَ', 'اَ'],
      ['بَ', 'اَ', 'اَ', 'اَ', 'اَ', 'بَ'],
      ['بَ', 'بَ', 'اَ', 'اَ', 'بَ', 'بَ'],
      ['بَ', 'اَ', 'بَ', 'اَ', 'بَ', 'اَ'],
      ['اَ', 'اَ', 'اَ', 'بَ', 'بَ', 'بَ'],
      // Baris paling bawah: SATU sel berisi 6 huruf, jadi satu blok saat
      // diketuk. Dua spasi di antara huruf mengatur jaraknya.
      ['اَ  بَ  اَ  بَ  اَ  بَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 1, data: _data);
  }
}