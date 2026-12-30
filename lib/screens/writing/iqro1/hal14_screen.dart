import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro14Screen extends StatelessWidget {
  const Iqro14Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    adaJudul: true, // baris pertama = judul, tanpa garis
    // Garis vertikal setiap 3 huruf: tiap baris isi jadi 3 balok
    hurufPerBalok: 3,
    // Dua baris terakhir (satu blok per baris) tanpa garis vertikal
    barisTanpaPembagi: {6, 7},
    baris: [
      // 0: judul, satu sel dengan dua spasi (shad di kanan, dhad di kiri)
      ['صَ  ضَ'],
      // 1-5: 9 huruf = 3 balok x 3 huruf.
      // Dibaca dari kanan ke kiri: balok kanan, tengah, kiri.
      ['صَ', 'اَ', 'ضَ', 'حَ', 'ضَ', 'رَ', 'اَ', 'صَ', 'ضَ'],
      ['شَ', 'اَ', 'ضَ', 'شَ', 'خَ', 'زَ', 'ضَ', 'رَ', 'بَ'],
      ['صَ', 'حَ', 'ثَ', 'صَ', 'دَ', 'زَ', 'دَ', 'شَ', 'ضَ'],
      ['سَ', 'حَ', 'ذَ', 'رَ', 'صَ', 'دَ', 'ضَ', 'تَ', 'ذَ'],
      ['ثَ', 'خَ', 'زَ', 'ضَ', 'جَ', 'ذَ', 'سَ', 'اَ', 'شَ'],
           // 6: deretan huruf berurutan, satu blok (satu sel)
      ['صَ  رَ  ضَ  اَ  بَ  تَ  ثَ  جَ  حَ  خَ'],
      // 7: deretan huruf berurutan, satu blok (satu sel)
      ['دَ  ذَ  رَ  زَ  سَ  شَ  صَ  ضَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 14, data: _data);
  }
}