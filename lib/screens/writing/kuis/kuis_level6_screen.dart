import 'package:flutter/material.dart';

import 'kuis_base_screen.dart';

class KuisLevel6Screen extends StatelessWidget {
  const KuisLevel6Screen({super.key});

  static const _soal = KuisSuaraSoal(
    bentuk: 'akhir',
    bentukLabel: 'Bentuk akhir',
    huruf: 'ـلَ',
    caption: 'di akhir kata!',
    contoh: 'ـلَ',
    bacaan: 'la', // tampil di sheet "Waktu habis!" dan kartu mikrofon
  );

  @override
  Widget build(BuildContext context) {
    return const KuisSuaraView(
      level: 6, // sebelumnya 2, sudah dibetulkan
      soal: _soal,
      batasWaktuDetik: 30, // durasi level ini, dalam detik
    );
  }
}