import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro26Screen extends StatelessWidget {
  const Iqro26Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    adaJudul: true, // baris pertama = judul, tanpa garis tengah
    hurufPerBalok: 3,
    // Tiga baris terakhir (deretan huruf berurutan) tanpa garis tengah
    barisTanpaPembagi: {5, 6, 7},
    baris: [
      // 0: baris judul
      ['هَ'],
      // 1-4: baris isi dengan garis tengah (semuanya 9 huruf),
      // dibaca dari kanan ke kiri
      ['هَ', 'مَ', 'شَ', 'جَ', 'هَ', 'دَ', 'دَ', 'وَ', 'مَ'],
      ['فَ', 'خَ', 'عَ', 'طَ', 'هَ', 'رَ', 'وَ', 'ضَ', 'حَ'],
      ['وَ', 'هَ', 'ظَ', 'كَ', 'مَ', 'نَ', 'زَ', 'هَ', 'قَ'],
      ['سَ', 'هَ', 'لَ', 'ذَ', 'خَ', 'صَ', 'جَ', 'هَ', 'هَ'],
      ['اَ  بَ  تَ  ثَ  جَ  حَ  خَ  دَ  ذَ'],
      ['رَ  زَ  سَ  شَ  صَ  ضَ  طَ  ظَ'],
      ['عَ  غَ  فَ  قَ  كَ  لَ  مَ  نَ  وَ  هَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 26, data: _data);
  }
}