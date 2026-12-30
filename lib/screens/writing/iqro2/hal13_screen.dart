import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro13Screen extends StatelessWidget {
  const Iqro13Screen({super.key});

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
      ['نَ هَ رَ = نَهَرَ'],
      // 1: dua blok. Contoh pertama di kanan.
      ['شَ هَ دَ = شَهَدَ', 'هَ لَ كَ = هَلَكَ'],
      // 2-7: empat sel per baris. Kanan -> kiri.
      ['رَهَقَ', 'كَهَنَ', 'سَهَيَ', 'لَالَفَ'],
      ['ضَهَشَ', 'كَهَلَ', 'هَيَمَ', 'لَاخَذَ'],
      ['لَهَبَ', 'عَهَدَ', 'ظَهَشَ', 'لَاجَزَ'],
      ['طَلَعَ', 'قَهَرَ', 'هَمَسَ', 'لَافَلَ'],
      ['مَنَ', 'كَلَ', 'سَيَ', 'كَيَ'],
      ['مَكَ', 'سَهَجَ', 'سَهَجَ', 'سَجَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 13,
      totalHalaman: 31,
      data: _data,
    );
  }
}