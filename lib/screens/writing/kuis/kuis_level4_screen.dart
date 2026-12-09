import 'package:flutter/material.dart';

import 'kuis_base_screen.dart';

class KuisLevel4Screen extends StatelessWidget {
  const KuisLevel4Screen({super.key});

  static const _soal = KuisSuaraSoal(
    bentuk: 'tengah',
    bentukLabel: 'Bentuk tengah',
    huruf: 'ـمُـ',
    caption: 'di tengah kata!',
    contoh: 'ـمُـ',
    bacaan: 'mu', // tampil di sheet "Waktu habis!" dan kartu mikrofon
  );

  @override
  Widget build(BuildContext context) {
    return const KuisSuaraView(
      level: 4, // sebelumnya 2, sudah dibetulkan
      soal: _soal,
      batasWaktuDetik: 30, // durasi level ini, dalam detik
    );
  }
}