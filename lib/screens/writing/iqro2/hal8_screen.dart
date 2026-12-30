import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro8Screen extends StatelessWidget {
  const Iqro8Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},

    // Baris layar 1 = b0 (k1)
    // Baris layar 2 = b0 (k2, k3) -> offset balok 1
    // Baris layar 3 = b1, baris 4 = b2, dst.
    nomorBarisAudio: [0, 0, 1, 2, 3, 4, 5, 6],
    offsetBalokAudio: [0, 1, 0, 0, 0, 0, 0, 0],

    baris: [
      // 0: satu sel di tengah.
      ['نَ فَ قَ = نَفَقَ'],
      // 1: dua contoh penyambungan. Sel pertama = bagian kanan.
      ['فَ قَ مَ = فَقَمَ', 'قَ فَ لَ = قَفَلَ'],
      // 2-7: empat blok per baris (tiap kata satu blok),
      // titik di tengah tanpa suara. Kanan -> kiri.
      ['فَرَغَ', 'نَفَلَ', '·', 'قَبَحَ', 'وَقَعَ'],
      ['فَصَحَ', 'جَرَمَ', '·', 'وَزَكَ', 'تَذَرَ'],
      ['هَيَرَ', 'يَخَضَ', '·', 'شَرَعَ', 'نَظَفَ'],
      ['يَدَكَ', 'ضَغَطَ', '·', 'ثَقَلَ', 'شَفَعَ'],
      ['عَظَمَ', 'يَسَرَ', '·', 'طَبَقَ', 'نَفَرَ'],
      ['عَقَمَ', 'فَرَدَ', '·', 'قَرَشَ', 'بَعَيَ'],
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