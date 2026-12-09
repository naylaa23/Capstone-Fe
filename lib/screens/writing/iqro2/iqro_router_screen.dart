import 'package:flutter/material.dart';

import '../iqro1/iqro_base_screen.dart';
import 'hal1_screen.dart';

/// Memilih layar halaman Iqro Jilid 2 sesuai nomor halaman.
/// Halaman yang filenya belum dibuat menampilkan "belum tersedia".
Widget iqroJilid2Screen(int halaman) {
  switch (halaman) {
    case 1:
      return const Iqro2Halaman1Screen();
    // Tambahkan halaman berikutnya di sini:
    // case 2:
    //   return const Iqro2Halaman2Screen();
    default:
      return IqroHalamanView(jilid: 2, halaman: halaman, data: null);
  }
}