import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro13Screen extends StatelessWidget {
  const Iqro13Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    adaJudul: true, // baris pertama = judul, tanpa garis
    // Garis vertikal setiap 3 huruf: tiap baris jadi 3 balok
    hurufPerBalok: 3,
    // Baris paling bawah (satu blok) tanpa garis vertikal
    barisTanpaPembagi: {7},
    baris: [
      // 0: baris judul
      ['صَ'],
      // 1-6: 9 huruf = 3 balok x 3 huruf.
      // Dibaca dari kanan ke kiri: balok kanan, tengah, kiri.
      ['صَ', 'اَ', 'شَ', 'صَ', 'شَ', 'زَ', 'سَ', 'رَ', 'صَ'],
      ['صَ', 'ثَ', 'ذَ', 'دَ', 'سَ', 'صَ', 'شَ', 'رَ', 'تَ'],
      ['سَ', 'خَ', 'صَ', 'حَ', 'صَ', 'دَ', 'ذَ', 'زَ', 'صَ'],
      ['حَ', 'ذَ', 'رَ', 'شَ', 'بَ', 'صَ', 'سَ', 'جَ', 'زَ'],
      ['صَ', 'دَ', 'خَ', 'صَ', 'جَ', 'ذَ', 'شَ', 'رَ', 'زَ'],
      ['ثَ', 'خَ', 'صَ', 'اَ', 'بَ', 'تَ', 'ثَ', 'جَ', 'حَ'],
      // 7: deretan huruf berurutan, satu blok (satu sel)
      ['خَ  دَ  ذَ  رَ  زَ  سَ  شَ  صَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 13, data: _data);
  }
}