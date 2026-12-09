import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro2Halaman1Screen extends StatelessWidget {
  const Iqro2Halaman1Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},
    baris: [
      // 0-1: dua kelompok per baris. Kelompok pertama ada di paling kanan.
      // Spasi memisahkan huruf (dibaca terpisah), tanpa spasi = tersambung.
      ['بَ تَ = بَتَ', 'بَ دَ = بَدَ'],
      ['تَ رَ = تَرَ', 'تَ وَ = تَوَ'],
      // 2-7: empat kata per baris, dibaca dari kanan ke kiri
      ['بَوَ', 'بَرَ', 'تَدَ', 'تَتَ'],
      ['بَبَ', 'بَذَ', 'تَرَ', 'تَزَ'],
      ['بَثَ', 'ثَتَ', 'تَذَ', 'زَثَ'],
      ['بَا', 'بَاتَ', 'تَا', 'تَاتَ'],
      ['ثَبَ', 'ثَرَ', 'بَرَ', 'تَوَ'],
      ['طَهَ', 'جَكَ', 'كَيَ', 'جَسَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    // totalHalaman: ganti sesuai jumlah halaman Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 1,
      totalHalaman: 31,
      data: _data,
    );
  }
}