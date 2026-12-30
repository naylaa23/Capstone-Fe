import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro12Screen extends StatelessWidget {
  const Iqro12Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},

    // Baris layar 1 = b0, baris 2 = b1, ... baris 8 = b7
    nomorBarisAudio: [0, 1, 2, 3, 4, 5, 6, 7],
    offsetBalokAudio: [0, 0, 0, 0, 0, 0, 0, 0],

    baris: [
      // 0: satu sel di tengah.
      ['جَ مَ عَ = جَمَعَ'],
      // 1-7: empat blok per baris (tiap kata satu blok),
      // titik di tengah tanpa suara. Kanan -> kiri.
      ['عَمَدَ', 'صَمَدَ', '·', 'ظَلَمَ', 'لَاخَذَ'],
      ['هَمَزَ', 'نَفَحَ', '·', 'غَنَمَ', 'لَاسَدَ'],
      ['يَمَنَ', 'بَلَغَ', '·', 'ظَمَا', 'لَامَرَ'],
      ['كَمَدَ', 'طَمَعَ', '·', 'ضَوَيَ', 'لَاقَمَ'],
      ['زَمَلَ', 'صَنَعَ', '·', 'مَلَكَ', 'لَاذَنَ'],
      ['هَجَمَ', 'كَذَبَ', '·', 'هَشَمَ', 'لَالَلَ'],
      ['ضَحَمَ', 'بَثَمَ', '·', 'قَلَمَ', 'لَاكَلَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 12,
      totalHalaman: 31,
      data: _data,
    );
  }
}