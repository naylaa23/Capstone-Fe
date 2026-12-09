import 'package:flutter/material.dart';

import 'kuis_base_screen.dart';

class KuisLevel9Screen extends StatelessWidget {
  const KuisLevel9Screen({super.key});

  static const _soal = KuisSuaraSoal(
    bentuk: 'kata',
    bentukLabel: 'Kata sambung',
    huruf: 'جَلَسَ',
    caption: '',
    contoh: 'جَلَسَ',
    bacaan: 'ja-la-sa',
    // Urut dari awal ke akhir kata. Di layar, "awal" muncul di sisi kanan.
    bagian: [
      KuisBagian(huruf: 'جَـ', label: 'awal'),
      KuisBagian(huruf: 'ـلَـ', label: 'tengah'),
      KuisBagian(huruf: 'ـسَ', label: 'akhir'),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const KuisSuaraView(
      level: 9,
      soal: _soal,
      batasWaktuDetik: 30, // durasi level ini, dalam detik
    );
  }
}