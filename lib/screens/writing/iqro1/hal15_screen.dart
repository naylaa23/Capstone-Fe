import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro15Screen extends StatelessWidget {
  const Iqro15Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    adaJudul: true, // baris pertama = judul, tanpa garis
    hurufPerBalok: 3, // garis vertikal setiap 3 huruf = 3 balok
    // Dua baris terakhir (satu blok per baris) tanpa garis vertikal
    barisTanpaPembagi: {6, 7},
    baris: [
      // 0: judul, hanya satu huruf (tha)
      ['طَ'],
      // 1-5: 9 huruf = 3 balok x 3 huruf.
      // Dibaca dari kanan ke kiri: balok kanan, tengah, kiri.
      ['طَ', 'اَ', 'ضَ', 'زَ', 'طَ', 'شَ', 'حَ', 'جَ', 'طَ'],
      ['تَ', 'صَ', 'ضَ', 'ذَ', 'طَ', 'سَ', 'زَ', 'دَ', 'طَ'],
      ['دَ', 'ضَ', 'صَ', 'سَ', 'رَ', 'طَ', 'شَ', 'ضَ', 'ثَ'],
      ['شَ', 'خَ', 'طَ', 'طَ', 'حَ', 'ذَ', 'بَ', 'صَ', 'ضَ'],
      ['ذَ', 'رَ', 'طَ', 'جَ', 'زَ', 'ضَ', 'ثَ', 'اَ', 'شَ'],
      // 6: deretan huruf berurutan, satu blok (dua spasi)
      ['سَ  خَ  طَ  اَ  بَ  تَ  ثَ  جَ  حَ  خَ'],
      // 7: deretan huruf berurutan, satu blok (dua spasi)
      ['دَ  ذَ  رَ  زَ  سَ  شَ  صَ  ضَ  طَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 15, data: _data);
  }
}