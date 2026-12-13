import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro15Screen extends StatelessWidget {
  const Iqro15Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    // Judul di bagian atas kotak (dua baris)
    instruksi: 'Bacaan Harus Jelas Beda\nMANA PANJANG - MANA PENDEK',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6},
    // Catatan di bawah kotak
    catatan: 'Bagus Dibaca dengan "Irama Nyanyian"',
    baris: [
      // Tiap baris berisi empat kata, dibaca dari kanan ke kiri.
      // Kata pertama = paling kanan.
      ['ثَابَتَ', 'ثَبَاتَ', 'ثَبَاتَا', 'ثَابَتَا'],
      ['زَابَدَ', 'زَبَادَ', 'زَبَادَا', 'زَابَدَا'],
      ['تَاوَبَ', 'تَوَابَ', 'تَوَابَا', 'تَاوَبَا'],
      ['جَاهَدَ', 'فَاعَلَ', 'ثَاقَلَ', 'كَاتَبَ'],
      ['نَاسَأَ', 'طَالَبَ', 'غَازَوَ', 'عَالَمَ'],
      ['حَاسَدَ', 'نَاعَمَ', 'لَاهَبَ', 'ضَالَلَ'],
      // Baris terakhir di desain tampak berisi lima kata
      ['نَانَا', 'نَنَانَ', 'نَنَانَ', 'نَنَا', 'نَنَانَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 15,
      totalHalaman: 31,
      data: _data,
    );
  }
}