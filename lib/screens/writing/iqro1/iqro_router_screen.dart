import 'package:flutter/material.dart';

import 'hal1_screen.dart';
import 'hal2_screen.dart';
import 'hal3_screen.dart';
import 'hal4_screen.dart';
import 'hal5_screen.dart';
import 'hal6_screen.dart';
import 'hal7_screen.dart';
import 'hal8_screen.dart';
import 'hal9_screen.dart';
import 'hal10_screen.dart';
import 'hal11_screen.dart';
import 'hal12_screen.dart';
import 'hal13_screen.dart';
import 'hal14_screen.dart';
import 'hal15_screen.dart';
import 'hal16_screen.dart';
import 'hal17_screen.dart';
import 'hal18_screen.dart';
import 'hal19_screen.dart';
import 'hal20_screen.dart';
import 'hal21_screen.dart';
import 'hal22_screen.dart';
import 'hal23_screen.dart';
import 'hal24_screen.dart';
import 'hal25_screen.dart';
import 'hal26_screen.dart';
import 'hal27_screen.dart';
import 'hal28_screen.dart';
import 'hal29_screen.dart';
import 'hal30_screen.dart';
import 'hal31_screen.dart';
import 'iqro_base_screen.dart';

/// Memilih layar halaman Iqro Jilid 1 sesuai nomor halaman.
/// Halaman yang filenya belum dibuat menampilkan "belum tersedia".
Widget iqroHalamanScreen(int halaman) {
  switch (halaman) {
    case 1:
      return const Iqro1Screen();
    case 2:
      return const Iqro2Screen();
    case 3:
      return const Iqro3Screen();
    case 4:
      return const Iqro4Screen();
    case 5:
      return const Iqro5Screen();
    case 6:
      return const Iqro6Screen();
    case 7:
      return const Iqro7Screen();
    case 8:
      return const Iqro8Screen();
    case 9:
      return const Iqro9Screen();
    case 10:
      return const Iqro10Screen();
    case 11:
      return const Iqro11Screen();
    case 12:
      return const Iqro12Screen();
    case 13:
      return const Iqro13Screen();
    case 14:
      return const Iqro14Screen();
    case 15:
      return const Iqro15Screen();
    case 16:
      return const Iqro16Screen();
    case 17:
      return const Iqro17Screen();
    case 18:
      return const Iqro18Screen();
    case 19:
      return const Iqro19Screen();
    case 20:
      return const Iqro20Screen();
    case 21:
      return const Iqro21Screen();
    case 22:
      return const Iqro22Screen();
    case 23:
      return const Iqro23Screen();
    case 24:
      return const Iqro24Screen();
    case 25:
      return const Iqro25Screen();
    case 26:
      return const Iqro26Screen();
    case 27:
      return const Iqro27Screen();
    case 28:
      return const Iqro28Screen();
    case 29:
      return const Iqro29Screen();
    case 30:
      return const Iqro30Screen();
    case 31:
      return const Iqro31Screen();
    default:
      return IqroHalamanView(halaman: halaman, data: null);
  }
}