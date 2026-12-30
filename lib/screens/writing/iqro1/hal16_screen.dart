import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro16Screen extends StatelessWidget {
  const Iqro16Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    adaJudul: true, // baris pertama = judul, tanpa garis
    hurufPerBalok: 3, // garis vertikal setiap 3 huruf = 3 balok
    // Dua baris terakhir (satu blok per baris) tanpa garis vertikal
    barisTanpaPembagi: {6, 7},
    baris: [
      // 0: judul, satu sel dengan dua spasi (tha di kanan, zha di kiri)
      ['طَ  ظَ'],
      // 1-5: 9 huruf = 3 balok x 3 huruf.
      // Dibaca dari kanan ke kiri: balok kanan, tengah, kiri.
      ['ظَ', 'اَ', 'طَ', 'بَ', 'طَ', 'ظَ', 'ظَ', 'حَ', 'ذَ'],
      ['سَ', 'ضَ', 'ظَ', 'دَ', 'صَ', 'ظَ', 'طَ', 'حَ', 'ذَ'],
      ['شَ', 'اَ', 'ظَ', 'سَ', 'رَ', 'صَ', 'زَ', 'خَ', 'طَ'],
      ['ثَ', 'رَ', 'ضَ', 'زَ', 'خَ', 'ضَ', 'تَ', 'ضَ', 'ظَ'],
      ['صَ', 'دَ', 'شَ', 'جَ', 'طَ', 'ضَ', 'شَ', 'طَ', 'ظَ'],
      // 6: deretan huruf berurutan, satu blok (dua spasi)
      ['اَ  بَ  تَ  ثَ  جَ  حَ  خَ  دَ  ذَ'],
      // 7: deretan huruf berurutan, satu blok (dua spasi)
      ['رَ  زَ  سَ  شَ  صَ  ضَ  طَ  ظَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 16, data: _data);
  }
}