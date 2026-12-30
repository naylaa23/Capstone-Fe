import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro4Screen extends StatelessWidget {
  const Iqro4Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},
    // Baris pertama = b0, baris kedua = b1, dst.
    nomorBarisAudio: [0, 1, 2, 3, 4, 5, 6, 7],

    baris: [
      // 0: sel pertama ada di paling kanan.
      ['جَ رَ = جَرَ', 'حَجَرَ'],
      // 1-7: 4 blok (satu kata per blok) dengan titik '·' di tengah.
      // Dibaca dari kanan ke kiri. Titik tidak punya suara.
      ['بَجَ', 'جَبَ', '·', 'خَدَ', 'نَدَ'],
      ['شَجَ', 'هَوَ', '·', 'خَزَ', 'يَتَ'],
      ['نَجَ', 'حَيَ', '·', 'جَسَ', 'يَشَ'],
      ['مَثَ', 'رَصَ', '·', 'يَضَ', 'خَطَ'],
      ['ظَنَ', 'دَعَ', '·', 'غَ زَ', 'نَفَ'],
      ['يَقَ', 'جَكَ', '·', 'خَلَ', 'يَيَ'],
      ['هَذَ', 'يَتَمَ', '·', 'نَجَحَ', 'جَيَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 4,
      totalHalaman: 31,
      data: _data,
    );
  }
}