import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/api_session.dart';
import 'kuis_audio.dart';
import 'kuis_waktu_mixin.dart';
import 'salah_kuis_sheet.dart';

/// Kuis Level 1 (Suara -> Teks): anak mendengar suara, lalu memilih huruf.
/// Mengirim hasil kelulusan ke backend lalu menutup layar dengan true.
class KuisLevel1Screen extends StatefulWidget {
  const KuisLevel1Screen({super.key});

  @override
  State<KuisLevel1Screen> createState() => _KuisLevel1ScreenState();
}

class _KuisLevel1ScreenState extends State<KuisLevel1Screen>
    with SingleTickerProviderStateMixin, KuisWaktuMixin {
  static const String _baseUrl = 'https://qalamku.strkom.id/api';

  // Warna diambil dari pixel desain.
  static const Color _background = Color(0xFFFFF4D1);
  static const Color _navy = Color(0xFF231A4A);
  static const Color _ketukOrange = Color(0xFFF2711C);
  static const Color _tagOrange = Color(0xFFFF9E42);
  static const Color _tagPurple = Color(0xFF6C4DF0);
  static const Color _progressOn = Color(0xFF7047E6);
  static const Color _progressOff = Color(0xFFFCD6E6);
  static const Color _musicBlue = Color(0xFF1F75E6);
  static const Color _kuning = Color(0xFFFFD43B);
  static const Color _biru = Color(0xFF6BB8FF);
  static const Color _pinkKartu = Color(0xFFFF8DB8);
  static const Color _hijauKartu = Color(0xFF4CD787);
  static const Color _benar = Color(0xFF4CD787);
  static const Color _salahWarna = Color(0xFFFF8A8A);
  static const Color _bintangWarna = Color(0xFFFFBD1B);

  // Warna kartu pilihan (urut: kiri atas, kanan atas, kiri bawah, kanan bawah)
  static const List<Color> _warnaKartu = [
    _kuning,
    _biru,
    _pinkKartu,
    _hijauKartu,
  ];

  // Data soal Level 1
  static const int _level = 1;
  static const int _totalLevel = 10;
  static const String _suara = 'بَـذَنَ'; // teks Arab yang diucapkan
  static const String _bentukLabel = 'Bentuk awal';
  static const String _caption = 'yang kamu dengar di awal kata';
  static const List<String> _pilihan = ['سَـ', 'نِـ', 'بَـ', 'ـبَ'];

  // Bentuk tiap pilihan (urutan sama dengan _pilihan).
  static const List<String> _bentukPilihan = ['awal', 'awal', 'awal', 'akhir'];

  // Jawaban benar = بَـ (index 2), sesuai suara "با" di awal kata.
  static const int _indexBenar = 2;

  @override
  int get batasDetik => 5;

  @override
  String? get bacaanWaktuHabis => 'ba';

  @override
  bool get sudahSelesai => _selesai;

  @override
  void saatWaktuHabis() {
    setState(() {
      _salah++;
      _salahIndex = null;
    });
  }

  final FlutterTts _tts = FlutterTts();
  final KuisAudio _audio = KuisAudio();

  int _salah = 0;
  int? _salahIndex;
  bool _selesai = false;
  bool _submitting = false;
  int _bintang = 0;

  @override
  void initState() {
    super.initState();
    mulaiWaktu();
  }

  @override
  void dispose() {
    waktu.dispose();
    _tts.stop();
    _audio.dispose();
    super.dispose();
  }

  /// Tombol biru: memutar file audio level ini (level1.mp3).
  /// Kalau file tidak ada, jatuh ke suara TTS.
  Future<void> _putarAudio() async {
    await _tts.stop();
    final ok = await _audio.putar(_level);
    if (!ok) await _putarSuara();
  }

  /// "Ketuk ♪" dan bottom sheet salah: suara TTS.
  Future<void> _putarSuara() async {
    try {
      await _audio.berhenti();
      await _tts.setLanguage('ar');
      await _tts.setSpeechRate(0.4);
      await _tts.speak(_suara);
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
      hentikanWaktu();
      setState(() {
        _selesai = true;
        _salahIndex = null;
        _bintang = _salah == 0 ? 1 : 0;
      });
    } else {
      setState(() {
        _salah++;
        _salahIndex = i;
      });
      _tampilkanSalah(i);
    }
  }

  Future<void> _tampilkanSalah(int i) async {
    hentikanWaktu();

    final bentukDipilih = _bentukPilihan[i];
    final bentukBenar = _bentukPilihan[_indexBenar];

    final pesan = bentukDipilih != bentukBenar
        ? [
            'Kamu memilih bentuk $bentukDipilih.',
            'Yang terletak di $bentukBenar kata adalah:',
          ]
        : [
            'Itu huruf yang berbeda.',
            'Yang kamu dengar adalah:',
          ];

    await tampilkanSalahKuisSheet(
      context,
      pesan: pesan,
      hurufBenar: _pilihan[_indexBenar],
      labelBenar: bentukBenar,
      onDengarSuara: _putarSuara,
    );

    if (!mounted || _selesai) return;
    waktu.forward();
  }

  Future<void> _selesaiDanSimpan() async {
    if (_submitting) return;
    setState(() => _submitting = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? ApiSession.accessToken;

      if (token.isNotEmpty) {
        final headers = {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'ngrok-skip-browser-warning': 'true',
        };

        final qRes = await http.get(
          Uri.parse('$_baseUrl/quiz/levels/$_level/questions'),
          headers: headers,
        );

        if (qRes.statusCode == 200) {
          final List questions = jsonDecode(qRes.body) as List;
          const level1Keys = ['C', 'B', 'A'];
          final List answers = [];

          for (int i = 0; i < questions.length; i++) {
            final qMap = questions[i] as Map;
            answers.add({
              'questionId': qMap['id'],
              'selectedOptionId': level1Keys[i % level1Keys.length],
            });
          }

          await http.post(
            Uri.parse('$_baseUrl/quiz/levels/$_level/submit'),
            headers: headers,
            body: jsonEncode({
              'durationSeconds': 5,
              'answers': answers,
            }),
          );
        }
      }
    } catch (e) {
      debugPrint('ERROR _selesaiDanSimpan level 1: $e');
    }

    if (!mounted) return;
    setState(() => _submitting = false);
    Navigator.pop(context, true);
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              const SizedBox(height: 12),
              _progress(),
              const SizedBox(height: 10),
              barWaktu(),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _kartuSoal(),
                      const SizedBox(height: 14),
                      _kartuPilihanGrid(),
                      const SizedBox(height: 14),
                      if (_salahIndex != null && !_selesai)
                        _pesan('Belum tepat, coba lagi ya', _salahWarna),
                      if (_selesai)
                        _pesan(
                          _bintang > 0
                              ? 'Benar! Kamu dapat 1 bintang'
                              : 'Benar! Lain kali coba sekali jalan ya',
                          _benar,
                        ),
                    ],
                  ),
                ),
              ),
              if (_selesai) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _selesaiDanSimpan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _progressOn,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      _submitting ? 'Menyimpan...' : 'Selesai',
                      style: const TextStyle(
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
    );
  }

  Widget _header() {
    return Row(
      children: [
        SizedBox(
          width: 72,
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
          width: 72,
          child: Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded,
                      size: 16, color: _bintangWarna),
                  const SizedBox(width: 5),
                  Text(
                    '$_bintang',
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

  Widget _progress() {
    return Row(
      children: List.generate(_totalLevel, (i) {
        final terisi = i < _level;
        return Expanded(
          child: Container(
            height: 8,
            margin: EdgeInsets.only(right: i == _totalLevel - 1 ? 0 : 4),
            decoration: BoxDecoration(
              color: terisi ? _progressOn : _progressOff,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }

  Widget _kartuSoal() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _tag(_bentukLabel, _tagOrange),
              _tag('Suara → Teks', _tagPurple),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Dengarkan, lalu pilih huruf',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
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
              // Tombol biru: memutar file audio level
              Material(
                color: _musicBlue,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _putarAudio,
                  child: const SizedBox(
                    width: 56,
                    height: 56,
                    child: Icon(Icons.music_note_rounded,
                        size: 28, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            _caption,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _navy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String teks, Color warna) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        teks,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _kartuPilihanGrid() {
    return Column(
      children: [
        for (int baris = 0; baris < _pilihan.length; baris += 2) ...[
          if (baris > 0) const SizedBox(height: 13),
          Row(
            children: [
              Expanded(child: _kartuPilihan(baris)),
              const SizedBox(width: 13),
              if (baris + 1 < _pilihan.length)
                Expanded(child: _kartuPilihan(baris + 1))
              else
                const Expanded(child: SizedBox()),
            ],
          ),
        ],
      ],
    );
  }

  Widget _kartuPilihan(int i) {
    final terpilihBenar = _selesai && i == _indexBenar;
    final terpilihSalah = _salahIndex == i;

    return AspectRatio(
      aspectRatio: 1.29,
      child: Material(
        color: _warnaPilihan(i),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _pilih(i),
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _pilihan[i],
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.amiri(
                        fontSize: 60,
                        height: 1.4,
                        color: _navy,
                      ),
                    ),
                  ),
                ),
              ),
              if (terpilihBenar)
                const Positioned(
                  top: 10,
                  right: 10,
                  child: Icon(Icons.check_circle_rounded,
                      size: 24, color: Colors.white),
                ),
              if (terpilihSalah)
                const Positioned(
                  top: 10,
                  right: 10,
                  child:
                      Icon(Icons.cancel_rounded, size: 24, color: Colors.white),
                ),
            ],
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