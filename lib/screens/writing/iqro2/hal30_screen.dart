import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro30Screen extends StatelessWidget {
  const Iqro30Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    // Kalimat di bagian atas kartu
    instruksi: 'EBTA — Bila bacaan telah benar makhrojnya (walau pelan)\n'
        'dan betul semua PANJANG - PENDEKNYA boleh naik ke\n'
        'jilid berikutnya ...............',
    legend: [],
    // Tidak ada garis vertikal, hanya garis antar baris
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6},
    // Urutan tiap baris: kanan -> kiri.
    // Tiap baris: lima kata.
    baris: [
      ['ثَابَتَ', 'اَذَانَ', 'صَافَحَا', 'خَطَايَاي'],
      ['تَوَابَ', 'هَمَزَ', 'خَافَتَا', 'لَضَلَلَا'],
      ['لَعَنَ', 'اَلَافَ', 'حَكَمَا', 'لَجَمَاعَ'],
      ['غَلَظَ', 'فَتَقٰى', 'نَذَارَا', 'قَالَ', 'بَلٰى'],
      ['فَطَغٰى', 'يَثٰمٰى', 'لَمَكَا', 'لَاطَاعَ'],
      ['شَهَادَ', 'فَقَضٰى', 'حَوَايَا', 'بَنَانَكَ'],
      ['مَلَأً', 'عَجَلَا', 'اَلَلَ', 'وَلَمَمَا'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 30,
      totalHalaman: 31,
      data: _data,
    );
  }
}