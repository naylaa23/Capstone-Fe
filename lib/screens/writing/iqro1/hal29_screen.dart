import 'package:flutter/material.dart';

import 'iqro_base_screen.dart';

class Iqro29Screen extends StatelessWidget {
  const Iqro29Screen({super.key});

  static const IqroHalaman _data = IqroHalaman(
    instruksi: '',
    legend: [],
    // Tidak ada baris judul. Semua baris isi memakai garis vertikal,
    // dibagi 3 balok per baris (tiap balok 3 huruf).
    hurufPerBalok: 3,
    baris: [
      // Dibaca dari kanan ke kiri: balok kanan, tengah, kiri.
      ['ثَ', 'بَ', 'تَ', 'جَ', 'حَ', 'خَ', 'دَ', 'ذَ', 'رَ'],
      ['زَ', 'سَ', 'شَ', 'اَ', 'صَ', 'ظَ', 'طَ', 'ظَ', 'عَ'],
      ['غَ', 'فَ', 'قَ', 'كَ', 'لَ', 'مَ', 'نَ', 'وَ', 'هَ'],
      ['حَ', 'هَ', 'لَ', 'بَ', 'يَ', 'نَ', 'ءَ', 'اَ', 'رَ'],
      ['بَ', 'عَ', 'ثَ', 'جَ', 'حَ', 'خَ', 'دَ', 'ذَ', 'رَ'],
      ['زَ', 'سَ', 'شَ', 'اَ', 'صَ', 'ضَ', 'طَ', 'ظَ', 'عَ'],
      ['غَ', 'فَ', 'قَ', 'كَ', 'لَ', 'مَ', 'نَ', 'وَ', 'هَ'],
      ['هَ', 'يَ', 'تَ', 'اَ', 'كَ', 'لَ', 'مَ', 'نَ', 'وَ'],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IqroHalamanView(halaman: 29, data: _data);
  }
}