import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';

import 'kuis_waktu_mixin.dart';
import 'salah_kuis_sheet.dart';

/// Kuis Level 8 (Suara -> Teks, kata sambung): anak mendengar kata,
/// lalu memilih tulisan yang tepat.
/// Menutup layar dengan Navigator.pop(context, true) saat "Lanjut" ditekan.
class KuisLevel8Screen extends StatefulWidget {
  /// Jumlah bintang yang sudah dimiliki sebelum level ini (tampil di pojok).
  final int totalBintang;

  const KuisLevel8Screen({super.key, this.totalBintang = 0});

  @override
  State<KuisLevel8Screen> createState() => _KuisLevel8ScreenState();
}

class _KuisLevel8ScreenState extends State<KuisLevel8Screen>
    with SingleTickerProviderStateMixin, KuisWaktuMixin {
  static const Color _background = Color(0xFFFFF3D6);
  static const Color _navy = Color(0xFF231A4A);
  static const Color _purple = Color(0xFF6C3FD6);
  static const Color _pinkDone = Color(0xFFFF6B9A);
  static const Color _pinkSoft = Color(0xFFFCD6E6);
  static const Color _tagOrange = Color(0xFFFF9A4D);
  static const Color _tagPurple = Color(0xFF6C4DF0);
  static const Color _ketukOrange = Color(0xFFF2711C);
  static const Color _musicBlue = Color(0xFF1F75E6);
  static const Color _benar = Color(0xFF4CD787);
  static const Color _salahWarna = Color(0xFFFF8A8A);
  static const Color _bintangWarna = Color(0xFFFFB800);

  // Warna kartu pilihan, urut dari atas ke bawah
  static const List<Color> _warnaKartu = [
    Color(0xFFFFD43B), // kuning
    Color(0xFF6BB8FF), // biru
    Color(0xFFFF8DB8), // pink
    Color(0xFF4CD787), // hijau
  ];

  // Data soal Level 8
  static const int _level = 8;
  static const int _totalLevel = 10;
  static const String _bentukLabel = 'Kata sambung';
  static const String _kataBenar = 'كَتَبَ'; // yang diucapkan & jawaban benar
  static const List<String> _pengecoh = ['كَبَتَ', 'تَكَبَ', 'بَكَتَ'];

  /// true = urutan pilihan diacak tiap kali soal dibuka.
  /// false = urutan persis seperti desain (jawaban benar selalu paling atas).
  static const bool _acak = true;

  // ---- Pengaturan timer (dipakai KuisWaktuMixin) ----

  /// Batas waktu level ini dalam detik.
  /// 5 detik = untuk tes. Ganti ke angka sebenarnya (mis. 30) setelah tes.
  @override
  int get batasDetik => 5;

  /// Cara baca latin yang tampil di sheet "Waktu habis!".
  @override
  String? get bacaanWaktuHabis => 'ka-ta-ba';

  @override
  bool get sudahSelesai => _selesai;

  /// Waktu habis dihitung sebagai salah (tidak dapat bintang).
  @override
  void saatWaktuHabis() {
    setState(() {
      _salah++;
      _salahIndex = null;
    });
  }

  final FlutterTts _tts = FlutterTts();
  late final List<String> _pilihan;

  int _salah = 0; // berapa kali salah
  int? _salahIndex; // pilihan salah yang terakhir diketuk
  bool _selesai = false; // sudah menjawab benar
  int _bintang = 0; // bintang yang didapat di level ini

  int get _indexBenar => _pilihan.indexOf(_kataBenar);

  @override
  void initState() {
    super.initState();
    _pilihan = [_kataBenar, ..._pengecoh];
    if (_acak) _pilihan.shuffle();
    mulaiWaktu();
  }

  @override
  void dispose() {
    waktu.dispose();
    _tts.stop();
    super.dispose();
  }

  Future<void> _putarSuara() async {
    try {
      await _tts.setLanguage('ar');
      await _tts.setSpeechRate(0.4);
      await _tts.speak(_kataBenar);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Suara belum bisa diputar di perangkat ini')),
      );
    }
  }

  void _pilih(int i) {
    if (_selesai) return;
    if (i == _indexBenar) {
      hentikanWaktu(); // timer berhenti saat jawaban benar
      setState(() {
        _selesai = true;
        _salahIndex = null;
        _bintang = _salah == 0 ? 1 : 0; // bintang jika benar di percobaan pertama
      });
    } else {
      setState(() {
        _salah++;
        _salahIndex = i;
      });
      _tampilkanSalah();
    }
  }

  /// Sheet "Belum tepat". Timer berhenti sementara selama sheet terbuka,
  /// lalu lanjut saat anak menekan "Coba lagi".
  Future<void> _tampilkanSalah() async {
    hentikanWaktu();

    await tampilkanSalahKuisSheet(
      context,
      pesan: const [
        'Susunan hurufnya belum tepat.',
        'Yang kamu dengar adalah:',
      ],
      hurufBenar: _kataBenar,
      onDengarSuara: _putarSuara,
    );

    if (!mounted || _selesai) return;
    waktu.forward(); // lanjutkan timer dari sisa waktu
  }

  Color _warnaPilihan(int i) {
    if (_selesai && i == _indexBenar) return _benar;
    if (_salahIndex == i) return _salahWarna;
    return _warnaKartu[i % _warnaKartu.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(),
                const SizedBox(height: 12),
                _progress(),
                const SizedBox(height: 10),
                barWaktu(),
                const SizedBox(height: 16),
                _kartuSoal(),
                const SizedBox(height: 14),
                for (int i = 0; i < _pilihan.length; i++) _kartuPilihan(i),
                const SizedBox(height: 14),
                if (_salahIndex != null && !_selesai)
                  _pesan('Belum tepat, coba lagi ya', _salahWarna),
                if (_selesai) ...[
                  _pesan(
                    _bintang > 0
                        ? 'Benar! Kamu dapat 1 bintang'
                        : 'Benar! Lain kali coba sekali jalan ya',
                    _benar,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _purple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text(
                        'Lanjut',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Tombol tutup, judul level, jumlah bintang
  Widget _header() {
    return Row(
      children: [
        SizedBox(
          width: 64,
          child: Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.maybePop(context),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.close_rounded, size: 22, color: _navy),
              ),
            ),
          ),
        ),
        const Expanded(
          child: Center(
            child: Text(
              'Level $_level dari $_totalLevel',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
          ),
        ),
        SizedBox(
          width: 64,
          child: Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded,
                      size: 16, color: _bintangWarna),
                  const SizedBox(width: 4),
                  Text(
                    '${widget.totalBintang + _bintang}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Bar progress: level lewat = pink tua, level ini = ungu, sisanya pink muda
  Widget _progress() {
    return Row(
      children: List.generate(_totalLevel, (i) {
        final nomor = i + 1;
        Color warna;
        if (nomor < _level) {
          warna = _pinkDone;
        } else if (nomor == _level) {
          warna = _purple;
        } else {
          warna = _pinkSoft;
        }
        return Expanded(
          child: Container(
            height: 8,
            margin: EdgeInsets.only(right: i == _totalLevel - 1 ? 0 : 4),
            decoration: BoxDecoration(
              color: warna,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }

  // Kartu putih: label, perintah, tombol "Ketuk ♪"
  Widget _kartuSoal() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _tag(_bentukLabel, _tagOrange),
              _tag('Dengar & pilih', _tagPurple),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Dengarkan, lalu pilih tulisan yang tepat',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: _navy,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _putarSuara,
                  child: const Text(
                    'Ketuk ♪',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: _ketukOrange,
                    ),
                  ),
                ),
              ),
              Material(
                color: _musicBlue,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _putarSuara,
                  child: const SizedBox(
                    width: 52,
                    height: 52,
                    child: Icon(Icons.music_note_rounded,
                        size: 26, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(String teks, Color warna) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        teks,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }

  // Satu kartu pilihan selebar layar, huruf runcing (Amiri) di tengah
  Widget _kartuPilihan(int i) {
    final terpilihBenar = _selesai && i == _indexBenar;
    final terpilihSalah = _salahIndex == i;

    return Padding(
      padding: EdgeInsets.only(bottom: i == _pilihan.length - 1 ? 0 : 10),
      child: Material(
        color: _warnaPilihan(i),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _pilih(i),
          child: SizedBox(
            height: 68,
            child: Stack(
              children: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 44),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _pilihan[i],
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.amiri(
                          fontSize: 42,
                          height: 1.4,
                          color: _navy,
                        ),
                      ),
                    ),
                  ),
                ),
                if (terpilihBenar)
                  const Positioned(
                    right: 14,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Icon(Icons.check_circle_rounded,
                          size: 26, color: Colors.white),
                    ),
                  ),
                if (terpilihSalah)
                  const Positioned(
                    right: 14,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Icon(Icons.cancel_rounded,
                          size: 26, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pesan(String teks, Color warna) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        teks,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: _navy,
        ),
      ),
    );
  }
}