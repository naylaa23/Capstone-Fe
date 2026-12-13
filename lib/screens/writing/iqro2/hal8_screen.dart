import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro8Screen extends StatelessWidget {
  const Iqro8Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},

    baris: [
      // 0: satu sel di tengah.
      ['نَ فَ قَ = نَفَقَ'],
      // 1: dua contoh penyambungan. Sel pertama = bagian kanan.
      ['فَ قَ مَ = فَقَمَ', 'قَ فَ لَ = قَفَلَ'],
      // 2-7: tiap baris dua sel, tiap sel dua kata.
      // Sel pertama = bagian kanan, sel kedua = bagian kiri.
      ['فَرَغَ  نَفَلَ', '·','قَبَحَ  وَقَعَ'],
      ['فَصَحَ  جَرَمَ','·', 'وَزَكَ  تَذَرَ'],
      ['هَيَرَ  يَخَضَ', '·','شَرَعَ  نَظَفَ'],
      ['يَدَكَ  ضَغَطَ','·', 'ثَقَلَ  شَفَعَ'],
      ['عَظَمَ  يَسَرَ','·', 'طَبَقَ  نَفَرَ'],
      ['عَقَمَ  فَرَدَ','·', 'قَرَشَ  بَعَيَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 8,
      totalHalaman: 31,
      data: _data,
    );
  }
}