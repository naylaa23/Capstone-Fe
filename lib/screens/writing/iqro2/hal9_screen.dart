import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';

class Iqro9Screen extends StatelessWidget {
  const Iqro9Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: 'Membacanya boleh PUTUS-PUTUS\nMeskipun digandeng hurufnya',
    legend: [],
    // Tidak ada garis vertikal sama sekali (hanya garis antar baris)
    barisTanpaPembagi: {0, 1, 2, 3, 4, 5, 6},

    baris: [
      // Bagian atas (3 baris, 4 blok per baris).
      // Sel pertama = kata paling kanan, titik di tengah tanpa suara.
      ['سَأَلَ', 'نَصَحَ', '·', 'بَيَعَ', 'يَقَنَ'],
      ['عَطَدَ', 'بَرَزَ', '·', 'وَقَبَ', 'صَرَفَ'],
      ['خَرَجَ', 'سَفَقَ', '·', 'ذَهَبَ', 'جَعَلَ'],

      // Bagian bawah (setelah kalimat instruksi).
      ['غَسَقَ', 'فَتَكَ', '·', 'وَضَعَ', 'نَفَسَ'],
      ['بَعَثَ', 'خَتَمَ', '·', 'سَفَلَ', 'حَشَرَ'],
      ['شَطَيَ', 'جَزَعَ', '·', 'فَقَدَ', 'نَظَمَ'],
      ['غَفَكَ', 'صَعَبَ', '·', 'وَسَقَ', 'حَيَثَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    // jilid: 2 wajib, supaya Berikutnya/Sebelumnya memakai router Jilid 2.
    return const IqroHalamanView(
      jilid: 2,
      halaman: 9,
      totalHalaman: 31,
      data: _data,
    );
  }
}