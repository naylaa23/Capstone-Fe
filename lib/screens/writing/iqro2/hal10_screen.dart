import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro10Screen extends StatelessWidget {
  const Iqro10Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},

    baris: [
      // 0: satu sel di tengah.
      ['كَ تَ بَ = كَتَبَ'],
      // 1: satu sel di tengah, dua tanda sama dengan.
      ['سَ كَ تَ = سَكَتَ = سَكَتَ'],
      // 2-7: tiap baris dua sel, tiap sel dua kata.
      // Sel pertama = bagian kanan, sel kedua = bagian kiri.
      ['كَذَبَ  اَكَلَ','·', 'حَكَمَ  تَرَكَ'],
      ['كَفَرَ  نَقَضَ', '·','نَكَحَ  فَتَيَ'],
      ['كَدَرَ  حَفَظَ', '·','زَكَأً  خَطَيَ'],
      ['كَتَعَ  ضَرَبَ', '·','ثَنَأً  مَعَكَ'],
      ['كَشَفَ  غَسَقَ', '·','وَبَرَ  فَصَلَ'],
      ['كَظَمَ خَـدَكַَ', '·','هَكَـذَ يَـدَكَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 10,
      totalHalaman: 31,
      data: _data,
    );
  }
}