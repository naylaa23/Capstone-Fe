import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro23Screen extends StatelessWidget {
  const Iqro23Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    adaJudul: true, // baris pertama = judul, tanpa garis tengah
    hurufPerBalok: 3,
    // Tiga baris terakhir (satu blok per baris) tanpa garis vertikal
    barisTanpaPembagi: {5, 6, 7},
    baris: [
      // 0: baris judul
      ['مَ'],
      // 1-4: 9 huruf = 3 balok x 3 huruf.
      // Dibaca dari kanan ke kiri: balok kanan, tengah, kiri.
      ['غَ', 'مَ', 'ضَ', 'لَ', 'مَ', 'سَ', 'جَ', 'مَ', 'عَ'],
      ['فَ', 'رَ', 'ضَ', 'كَ', 'رَ', 'مَ', 'خَ', 'لَ', 'طَ'],
      ['صَ', 'مَ', 'دَ', 'ظَ', 'تَ', 'ذَ', 'مَ', 'زَ', 'قَ'],
      ['شَ', 'مَ', 'لَ', 'فَ', 'كَ', 'حَ', 'غَ', 'مَ', 'مَ'],
      // 5: deretan huruf berurutan, satu blok (dua spasi)
      ['اَ  بَ  تَ  ثَ  جَ  حَ  خَ  دَ  ذَ'],
      // 6: deretan huruf berurutan, satu blok (dua spasi)
      ['رَ  زَ  سَ  شَ  صَ  ضَ  طَ  ظَ'],
      // 7: deretan huruf berurutan, satu blok (dua spasi)
      ['عَ  غَ  فَ  قَ  كَ  لَ  مَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 23, data: _data);
  }
}