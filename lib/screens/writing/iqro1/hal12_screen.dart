import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro12Screen extends StatelessWidget {
  const Iqro12Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    adaJudul: true, // baris pertama = judul, tanpa garis
    // Garis vertikal setiap 3 huruf: tiap baris isi jadi 3 balok
    hurufPerBalok: 3,
    // Baris paling bawah (satu blok) tanpa garis vertikal
    barisTanpaPembagi: {7},
    // Judul dibuat sedikit lebih besar seperti di gambar
    ukuranFontBaris: {0: 48},
    baris: [
      // 0: judul, satu sel supaya dua huruf dempet (sin di kanan, syin di kiri)
      ['سَ شَ'],
      // 1-6: 9 huruf = 3 balok x 3 huruf, dibaca kanan ke kiri
      ['سَ', 'اَ', 'شَ', 'سَ', 'شَ', 'شَ', 'زَ', 'تَ', 'شَ'],
      ['شَ', 'ذَ', 'ثَ', 'دَ', 'رَ', 'سَ', 'شَ', 'تَ', 'ذَ'],
      ['زَ', 'حَ', 'ثَ', 'خَ', 'شَ', 'بَ', 'جَ', 'رَ', 'سَ'],
      ['سَ', 'شَ', 'اَ', 'رَ', 'شَ', 'ذَ', 'حَ', 'سَ', 'دَ'],
      ['ذَ', 'خَ', 'زَ', 'اَ', 'سَ', 'شَ', 'شَ', 'زَ', 'رَ'],
      ['خَ', 'سَ', 'دَ', 'شَ', 'زَ', 'جَ', 'اَ', 'بَ', 'تَ'],
      // 7: deretan huruf berurutan, satu blok (satu sel)
      ['ثَ  جَ  حَ  خَ  دَ  ذَ  رَ  زَ  سَ  شَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 12, data: _data);
  }
}