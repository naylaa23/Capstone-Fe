import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro16Screen extends StatelessWidget {
  const Iqro16Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal, hanya garis antar baris
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},
    // Kotak peringatan di tengah, menutupi baris 3 dan 4
    kotakTengah: IqroKotakTengah(
      dariBaris: 3,
      sampaiBaris: 4,
      teks: 'Keliru Baca\nPanjang - Pendek\nA d a l a h',
      teksTebal: 'KESALAHAN BESAR !!',
    ),
    // Urutan tiap baris: kanan -> kiri
    baris: [
      // 0: empat sel
      ['أَصَابَ', 'اَعَادَ', 'خَلَاقَ', 'ظَهَارَ'],
      // 1
      ['يَشَاأَ', 'اَقَامَ', 'ظَمَأَ', 'طَمَعَ'],
      // 2
      ['غَاسَقَ', 'قَاتَلَ', 'وَاعَدَ', 'جَامَعَ'],
      // 3: dua sel (kanan & kiri), tengah = kotak
      ['لَامَنَعَ', 'لَاثَرَ'],
      // 4: dua sel (kanan & kiri), tengah = kotak
      ['لَاخَكَ', 'فَهَمَنَ'],
      // 5
      ['نَبَذَ', 'حَلَلَ', 'بَلَغَ', 'زَاهَقَ'],
      // 6
      ['اَفَلَا', 'غَمَدَ', 'مَلَكَا', 'فَلَهَا'],
      // 7: satu baris panjang dipisah titik
      ['تَشَابَهَا  •  مَاعَرَفَا  •  وَصَلَوَاتَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(
      jilid: 2,
      halaman: 16,
      totalHalaman: 31,
      data: _data,
    );
  }
}