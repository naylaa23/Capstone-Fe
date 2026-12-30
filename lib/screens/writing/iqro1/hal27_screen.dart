import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro27Screen extends StatelessWidget {
  const Iqro27Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    adaJudul: true, // baris pertama = judul, tanpa garis tengah
    hurufPerBalok: 3,
    // Tiga baris terakhir (satu blok per baris) tanpa garis vertikal
    barisTanpaPembagi: {5, 6, 7},
    baris: [
      // 0: baris judul
      ['يَ'],
      // 1-4: 9 huruf = 3 balok x 3 huruf.
      // Dibaca dari kanan ke kiri: balok kanan, tengah, kiri.
      ['ضَ', 'يَ', 'رَ', 'ضَ', 'حَ', 'يَ', 'زَ', 'يَ', 'نَ'],
      ['سَ', 'يَ', 'غَ', 'وَ', 'كَ', 'لَ', 'هَ', 'يَ', 'خَ'],
      ['طَ', 'هَ', 'ظَ', 'شَ', 'يَ', 'عَ', 'وَ', 'قَ', 'فَ'],
      ['هَ', 'يَ', 'مَ', 'جَ', 'ذَ', 'ثَ', 'يَ', 'دَ', 'يَ'],
      ['اَ  بَ  تَ  ثَ  جَ  حَ  خَ  دَ  ذَ  رَ  زَ'],
      ['سَ  شَ  صَ  ضَ  طَ  ظَ  عَ  غَ'],
      ['فَ  قَ  كَ  لَ  مَ  نَ  وَ  هَ  يَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 27, data: _data);
  }
}