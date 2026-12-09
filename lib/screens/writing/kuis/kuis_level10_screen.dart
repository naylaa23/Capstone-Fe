import 'package:flutter/material.dart';

import 'kuis_base_screen.dart';

class KuisLevel10Screen extends StatelessWidget {
  const KuisLevel10Screen({super.key});

  static const _soal = KuisSuaraSoal(
    bentuk: 'kata',
    bentukLabel: 'Kata sambung',
    huruf: 'نَصَرَ',
    caption: '',
    contoh: 'نَصَرَ',
    bacaan: 'na-sha-ra',
    // Urut dari awal ke akhir kata. Di layar, "awal" muncul di sisi kanan.
    bagian: [
      KuisBagian(huruf: 'نَـ', label: 'awal'),
      KuisBagian(huruf: 'ـصَـ', label: 'tengah'),
      KuisBagian(huruf: 'ـرَ', label: 'akhir'),
    ],
  );

  @override
  Widget build(BuildContext context) {
    // Level 10 punya timer 20 detik
    return const KuisSuaraView(level: 10, soal: _soal, batasWaktuDetik: 20);
  }
}