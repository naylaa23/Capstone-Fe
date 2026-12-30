import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro1Screen extends StatelessWidget {
  const Iqro1Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},
    // Garis di bawah baris contoh kedua putus-putus
    barisGarisPutus: {1},
    // Dua baris contoh = b0 (contoh 1 = k1,k2 | contoh 2 = k3,k4),
    // lalu baris تَتَ = b1, dst.
    nomorBarisAudio: [0, 0, 1, 2, 3, 4, 5, 6],
    offsetBalokAudio: [0, 2, 0, 0, 0, 0, 0, 0],
    baris: [
      // 0-1: dua kelompok per baris. Kelompok pertama ada di paling kanan.
      ['بَ تَ = بَتَ', 'بَ دَ = بَدَ'],
      ['تَ رَ = تَرَ', 'تَ وَ = تَوَ'],
      // 2-7: empat kata per baris, dibaca dari kanan ke kiri
      ['تَتَ', 'تَدَ', 'بَرَ', 'بَوَ'],
      ['بَبَ', 'بَذَ', 'تَرَ', 'تَزَ'],
      ['بَثَ', 'تَذَ', 'ثَتَ', 'زَثَ'],
      ['بَاَ', 'بَاتَ', 'تَاَ', 'تَاتَ'],
      ['ثَبَ', 'ثَرَ', 'بَرَ', 'تَوَ'],
      ['طَ هَ', 'جَ كَ', 'كَ يَ', 'جَ سَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 1,
      totalHalaman: 31,
      data: _data,
    );
  }
}