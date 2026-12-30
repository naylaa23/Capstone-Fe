import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro5Screen extends StatelessWidget {
  const Iqro5Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},

    // Baris layar 0 dan 1 sama-sama b0 (4 contoh = b0_k1..b0_k4).
    // Baris layar ke-4 dan ke-5 sengaja ditukar (b3 dan b2).
    nomorBarisAudio: [0, 0, 1, 3, 2, 4, 5, 6],
    // Baris layar 1 menambah nomor balok 2, jadi k1,k2 menjadi k3,k4.
    offsetBalokAudio: [0, 2, 0, 0, 0, 0, 0, 0],

    baris: [
      // 0-1: dua contoh penyambungan per baris. Sel pertama = bagian kanan.
      ['سَ دَ = سَدَ', 'شَ رَ = شَرَ'],
      ['صَ دَ = صَدَ', 'ضَ رَ = ضَرَ'],
      // 2-7: empat sel per baris. Kanan -> kiri.
      ['سَنَ', 'بَسَ', 'شَتَ', 'يَسَ'],
      ['سَيَ', 'صَلَ', 'غَ وَ', 'شَقَ'],
      ['ثَرَ', 'صَحَ', 'نَمَ', 'عَ ذَ'],
      ['نَظَ', 'ضَفَ', 'طَ هَ', 'نَزَ'],
      ['قَكَ', 'خَشَ', 'نَذَ', 'صَدَ'],
      ['جَمَ', 'شَأً', 'يَيَ', 'يَضَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 5,
      totalHalaman: 31,
      data: _data,
    );
  }
}