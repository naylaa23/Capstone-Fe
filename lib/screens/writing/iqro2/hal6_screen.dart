import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro6Screen extends StatelessWidget {
  const Iqro6Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},

    // Baris layar 1 = b0 (k1, k2)
    // Baris layar 2 = b0 (k3)  -> offset balok 2
    // Baris layar 3 = b1, baris 4 = b2, dst.
    nomorBarisAudio: [0, 0, 1, 2, 3, 4, 5, 6],
    offsetBalokAudio: [0, 2, 0, 0, 0, 0, 0, 0],

    baris: [
      // 0: dua contoh penyambungan. Sel pertama = bagian kanan.
      ['عَ دَ = عَدَ', 'بَ عَ = بَعَ'],
      // 1: satu sel di tengah.
      ['بَ عَ دَ = بَعَدَ'],
      // 2: empat blok (tiap kata satu blok), titik di tengah tanpa suara.
      ['رَعَتَ', 'تَعَرَ', '·', 'عَتَرَ', 'رَتَعَ'],
      ['عَبَصَ',  'صَعَبَ','·', 'يَغَضَ' ,  'غَيَضَ'],
      ['حَذَرَ ', 'جَعَلَ', '·','شَطَكَ', 'نَبَغَ' ],
      ['غَيَنَ', 'ثَغَفَ', '·','عَتَقَ ' , 'مَنَعَ'],
      ['ثَقَلَ ', 'نَظَمَ', '·','رَهَقَ ' , 'وَسَعَ'],
      ['عَزَلَ ','نَعَسَ', '·','غَوَضَ',  'يَغَضَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 6,
      totalHalaman: 31,
      data: _data,
    );
  }
}