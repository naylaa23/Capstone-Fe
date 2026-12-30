import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro7Screen extends StatelessWidget {
  const Iqro7Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi:
        'Jika bacaan sering dipanjang-panjangkan karena berfikir membacanya putus-putus saja !',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6},

    // Baris layar 1 = b1, baris 2 = b2, ... baris 7 = b7
    nomorBarisAudio: [1, 2, 3, 4, 5, 6, 7],
    offsetBalokAudio: [0, 0, 0, 0, 0, 0, 0],

    baris: [
      // Bagian atas (3 baris, 4 kata per baris).
      // Sel pertama = kata paling kanan, sel terakhir = kata paling kiri.
      ['غَأَعَ', 'خَطَبَ', 'هَدَمَ', 'رَخَقَ'],
      ['عَظَمَ', 'صَرَفَ', 'عَنَقَ', 'يَسَعَ'],
      ['وَجَدَ', 'شَغَلَ', 'غَسَقَ', 'ضَحَكَ'],

      // Bagian bawah (setelah kalimat instruksi).
      ['طَلَبَ', 'أَخَذَ', 'وَضَعَ', 'ظَجَرَ'],
      ['عَبَسَ', 'بَتَقَ', 'فَتَحَ', 'ذَظَعَ'],
      ['صَعَدَ', 'طَعَنَ', 'شَبَرَ', 'غَضَبَ'],
      ['غَزَرَ', 'حَسَنَ', 'نَشَطَ', 'رَجَعَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 7,
      totalHalaman: 31,
      data: _data,
    );
  }
}