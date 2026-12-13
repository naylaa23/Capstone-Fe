import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro11Screen extends StatelessWidget {
  const Iqro11Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6, 7},

    baris: [
      // 0: tiga sel. Kanan -> kiri.
      ['لَ', 'لَنَا', 'اَ'],
      // 1: kanan = contoh, kiri = keterangan kecil.
      ['لَـ... لَلَـ...', 'Bila di muka/di tengah\nBukan ا tapi لَ'],
      // 2: dua contoh penyambungan.
      ['لَ بَ دَ = لَبَدَ', 'لَ اَ = لَاَ = لَاَ'],
      // 3-7: tiga sel per baris. Kanan -> kiri.
      ['جَ لَ لَ','·', 'جَلَلَ','·', 'لَاَجَلَ'],
      ['لَسَأَلَ', '·', 'لَضَلَلَ', '·', 'لَنَبَأً'],
      ['وَمَلَا', '·', 'لَاكَلَ', '·', 'فَبَلَغَ'],
      ['لَسَلَكَ', '·', 'وَخَطَأً', '·', 'وَخَلَا'],
      ['سَالَكَ', '·', 'لَلَامَ', '·', 'وَحَلَلَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 11,
      totalHalaman: 31,
      data: _data,
    );
  }
}