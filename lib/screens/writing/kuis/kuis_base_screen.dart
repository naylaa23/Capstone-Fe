import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/api_session.dart';
import 'benar_kuis_sheet.dart';
import 'hampir_kuis_sheet.dart';
import 'waktu_kuis_sheet.dart';

/// Satu kartu kecil rincian huruf di bawah kata (mis. awal / tengah / akhir).
class KuisBagian {
  final String huruf; // mis. "جَـ"
  final String label; // mis. "awal"

  const KuisBagian({required this.huruf, required this.label});
}

/// Data satu soal "Lihat & ucapkan": anak melihat tulisan lalu mengucapkannya.
class KuisSuaraSoal {
  final String bentuk; // "awal", "tengah", "akhir", atau "kata"
  final String bentukLabel; // mis. "Bentuk awal"
  final String huruf; // tulisan yang tampil, mis. "تـ" atau "جَلَسَ"
  final String caption; // keterangan di bawah; isi '' kalau tidak perlu
  final String contoh; // teks Arab yang diucapkan saat "Dengar contoh"

  /// Cara baca latin, tampil di kartu mikrofon, mis. "ja-la-sa".
  final String? bacaan;

  /// Kartu kecil rincian huruf. Urutkan dari awal ke akhir kata.
  /// Kosong = tidak ditampilkan.
  final List<KuisBagian> bagian;

  /// Tulisan Arab yang "terdengar" saat ucapan salah (kartu "Terdengar:" di
  /// sheet "Hampir tepat!"). Sementara diisi manual; nanti diganti hasil
  /// pengenal suara. null = kartu putih disembunyikan.
  final String? terdengarSalah;

  /// Penjelasan kesalahan di sheet "Hampir tepat!", mis.
  /// ['Huruf awal dibaca "ji", seharusnya "ja".']. null = teks umum.
  final List<String>? petunjukSalah;

  const KuisSuaraSoal({
    required this.bentuk,
    required this.bentukLabel,
    required this.huruf,
    required this.caption,
    required this.contoh,
    this.bacaan,
    this.bagian = const [],
    this.terdengarSalah,
    this.petunjukSalah,
  });
}

enum _Fase { diam, mendengar, benar, salah, izin, habis }

/// Tampilan layar soal "Lihat & ucapkan", dipakai oleh level bertipe mikrofon.
class KuisSuaraView extends StatefulWidget {
  final int level;
  final int totalLevel;
  final KuisSuaraSoal soal;

  /// Jumlah bintang yang sudah dimiliki sebelum level ini (tampil di pojok).
  final int totalBintang;

  /// Batas waktu dalam detik. null = tanpa timer (default).
  final int? batasWaktuDetik;

  const KuisSuaraView({
    super.key,
    required this.level,
    required this.soal,
    this.totalLevel = 10,
    this.totalBintang = 0,
    this.batasWaktuDetik,
  });

  @override
  State<KuisSuaraView> createState() => _KuisSuaraViewState();
}

class _KuisSuaraViewState extends State<KuisSuaraView>
    with TickerProviderStateMixin {
  static const String _baseUrl = 'http://localhost:3000/api';

  static const Color _background = Color(0xFFFFF3D6);
  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _purple = Color(0xFF6C3FD6);
  static const Color _pinkDone = Color(0xFFF0558B);
  static const Color _pinkSoft = Color(0xFFFCD6E6);
  static const Color _pinkCard = Color(0xFFFF8DB8);
  static const Color _lilacCard = Color(0xFFF1EAFF);
  static const Color _orange = Color(0xFFFF9A4D);
  static const Color _orangeMic = Color(0xFFF77F1E);
  static const Color _teal = Color(0xFF2BA39A);
  static const Color _yellow = Color(0xFFFFC83A);
  static const Color _red = Color(0xFFE8394D);
  static const Color _grayMic = Color(0xFF9A9AA8);
  static const Color _greenCard = Color(0xFF4CD787);
  static const Color _greenDark = Color(0xFF1FA64A);

  /// MODE DEMO: pengenalan suara dan izin mikrofon belum tersambung ke
  /// perangkat sungguhan.
  ///  - _demoBenar = false           -> tampil sheet kuning "Hampir tepat!"
  ///  - _demoIzinDiberikan = false   -> tampil kartu putih "Izinkan akses mikrofon"
  static const bool _demoBenar = true;
  static const bool _demoIzinDiberikan = true;

  /// Batas percobaan yang ditampilkan di sheet "Hampir tepat!".
  static const int _maksPercobaan = 3;

  /// UNTUK TES: kalau diisi angka (mis. 5), semua level memakai batas waktu
  /// ini dan mengabaikan nilai dari file level. Setelah selesai tes, ubah
  /// jadi null supaya durasi kembali mengikuti file level.
  static int? get _ujiBatasDetik => 5;

  /// Batas waktu yang dipakai: angka tes kalau ada, kalau tidak dari level.
  int? get _batas => _ujiBatasDetik ?? widget.batasWaktuDetik;

  final FlutterTts _tts = FlutterTts();
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  /// Timer hitung mundur (null kalau level ini tanpa batas waktu).
  AnimationController? _waktu;
  Timer? _timer;
  late DateTime _waktuMulai;

  _Fase _fase = _Fase.diam;
  bool _izinMic = _demoIzinDiberikan;
  bool _sudahSubmit = false;
  int _salah = 0;
  int _bintang = 0; // bintang yang didapat di level ini

  KuisSuaraSoal get _soal => widget.soal;

  @override
  void initState() {
    super.initState();
    _waktuMulai = DateTime.now();
    final batas = _batas;
    if (batas != null) {
      _waktu = AnimationController(
        vsync: this,
        duration: Duration(seconds: batas),
      )
        ..addStatusListener(_statusWaktu)
        ..forward();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _waktu?.dispose();
    _pulse.dispose();
    _tts.stop();
    super.dispose();
  }

  void _statusWaktu(AnimationStatus status) {
    if (status == AnimationStatus.completed) _waktuHabis();
  }

  Future<void> _waktuHabis() async {
    if (!mounted || _fase == _Fase.benar) return;
    _timer?.cancel();
    _pulse.stop();
    _pulse.reset();
    setState(() {
      _salah++; // kehabisan waktu = tidak dapat bintang
      _fase = _Fase.habis;
    });

    final aksi = await tampilkanWaktuKuisSheet(
      context,
      bacaan: _soal.bacaan,
    );
    if (!mounted) return;

    if (aksi == WaktuKuisAksi.kembaliKeLevel) {
      Navigator.pop(context);
    } else {
      _ulangiDariAwal();
    }
  }

  /// Dari sheet / kartu "Waktu habis!": timer diulang dari awal.
  void _ulangiDariAwal() {
    _waktuMulai = DateTime.now();
    _waktu?.forward(from: 0);
    setState(() => _fase = _Fase.diam);
  }

  Future<void> _dengarContoh() async {
    try {
      await _tts.setLanguage('ar');
      await _tts.setSpeechRate(0.4);
      await _tts.speak(_soal.contoh);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Suara belum bisa diputar di perangkat ini'),
        ),
      );
    }
  }

  void _tapMic() {
    if (_fase == _Fase.benar || _fase == _Fase.habis) return;
    if (_fase == _Fase.mendengar) {
      _berhenti();
    } else {
      _mulaiMendengar();
    }
  }

  void _mulaiMendengar() {
    if (!_izinMic) {
      _waktu?.stop();
      setState(() => _fase = _Fase.izin);
      return;
    }

    _waktu?.forward();
    setState(() => _fase = _Fase.mendengar);
    _pulse.repeat(reverse: true);

    _timer = Timer(const Duration(seconds: 3), () => _hasil(_demoBenar));
  }

  void _berhenti() {
    _timer?.cancel();
    _pulse.stop();
    _pulse.reset();
    setState(() => _fase = _Fase.diam);
  }

  void _hasil(bool benar) {
    if (!mounted) return;
    _pulse.stop();
    _pulse.reset();
    setState(() {
      if (benar) {
        _waktu?.stop();
        _fase = _Fase.benar;
        _bintang = _salah == 0 ? 1 : 0;
      } else {
        _salah++;
        _fase = _Fase.salah;
      }
    });
    if (benar) {
      _tampilkanBenar();
    } else {
      _tampilkanHampir();
    }
  }

  /// Kirim hasil level kuis ke NestJS agar Level Kuis di Profil,
  /// peringkat Room, dan jumlah bintang tersimpan ke PostgreSQL.
  Future<void> _submitQuizKeServer() async {
    if (_sudahSubmit) return;
    _sudahSubmit = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? ApiSession.accessToken;
      if (token.isEmpty) return;

      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'ngrok-skip-browser-warning': 'true',
      };

      final qRes = await http.get(
        Uri.parse('$_baseUrl/quiz/levels/${widget.level}/questions'),
        headers: headers,
      );

      if (qRes.statusCode != 200) {
        debugPrint(
          'Gagal ambil soal kuis level ${widget.level}: ${qRes.statusCode}',
        );
        return;
      }

      final List questions = jsonDecode(qRes.body) as List;
      const level1Keys = ['C', 'B', 'A'];
      final List answers = [];

      for (int i = 0; i < questions.length; i++) {
        final qMap = questions[i] as Map;
        final correctOption = widget.level == 1
            ? level1Keys[i % level1Keys.length]
            : 'B';
        answers.add({
          'questionId': qMap['id'],
          'selectedOptionId': correctOption,
        });
      }

      final durasi =
          DateTime.now().difference(_waktuMulai).inSeconds.clamp(1, 3600);

      final submitRes = await http.post(
        Uri.parse('$_baseUrl/quiz/levels/${widget.level}/submit'),
        headers: headers,
        body: jsonEncode({
          'durationSeconds': durasi,
          'answers': answers,
        }),
      );

      if (submitRes.statusCode == 200 || submitRes.statusCode == 201) {
        final Map result = jsonDecode(submitRes.body) as Map;
        final int earned = (result['starsEarned'] as num?)?.toInt() ?? _bintang;
        if (mounted) {
          setState(() => _bintang = earned);
        }
      } else {
        debugPrint(
          'Gagal submit kuis level ${widget.level}: ${submitRes.statusCode} ${submitRes.body}',
        );
      }
    } catch (e) {
      debugPrint('ERROR _submitQuizKeServer: $e');
    }
  }

  /// Sheet hijau "Bacaanmu tepat!". Setelah tombolnya ditekan, layar level
  /// ditutup dengan hasil true.
  Future<void> _tampilkanBenar() async {
    await _submitQuizKeServer();
    if (!mounted) return;

    final bacaan = _soal.bacaan;

    await tampilkanBenarKuisSheet(
      context,
      judul: 'Bacaanmu tepat!',
      subjudul: bacaan != null ? 'Terdengar: $bacaan' : null,
      tulisan: _soal.huruf,
      bintang: _bintang,
      teksTombol: widget.level < widget.totalLevel
          ? 'Lanjut ke level ${widget.level + 1}'
          : 'Selesai',
    );
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  /// Sheet kuning "Hampir tepat!". Timer berhenti selama sheet terbuka.
  Future<void> _tampilkanHampir() async {
    _waktu?.stop();

    final cobaLagi = await tampilkanHampirKuisSheet(
      context,
      pesan: _soal.petunjukSalah ??
          const [
            'Ucapanmu belum tepat.',
            'Dengar contoh dulu, lalu ucapkan lagi.',
          ],
      terdengar: _soal.terdengarSalah,
      percobaan: _salah,
      maksPercobaan: _maksPercobaan,
      onDengarContoh: _dengarContoh,
    );
    if (!mounted) return;

    if (cobaLagi == true) {
      _mulaiMendengar();
    } else {
      _waktu?.forward();
      setState(() => _fase = _Fase.diam);
    }
  }

  void _bukaPengaturan() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Buka Pengaturan, lalu izinkan mikrofon untuk aplikasi'),
      ),
    );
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
                if (_waktu != null) ...[
                  const SizedBox(height: 10),
                  _barWaktu(),
                ],
                const SizedBox(height: 16),
                _kartuSoal(),
                const SizedBox(height: 14),
                _kartuBawah(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _kartuBawah() {
    switch (_fase) {
      case _Fase.benar:
        return _kartuBenar();
      case _Fase.salah:
        return _kartuCobaLagi();
      case _Fase.izin:
        return _kartuIzin();
      case _Fase.habis:
        return _kartuHabis();
      case _Fase.diam:
      case _Fase.mendengar:
        return _kartuMic();
    }
  }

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
        Expanded(
          child: Center(
            child: Text(
              'Level ${widget.level} dari ${widget.totalLevel}',
              style: const TextStyle(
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
                      size: 16, color: Color(0xFFFFB800)),
                  const SizedBox(width: 4),
                  Text(
                    '${widget.totalBintang}',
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
      children: List.generate(widget.totalLevel, (i) {
        final nomor = i + 1;
        Color warna;
        if (nomor < widget.level) {
          warna = _pinkDone;
        } else if (nomor == widget.level) {
          warna = _purple;
        } else {
          warna = _pinkSoft;
        }
        return Expanded(
          child: Container(
            height: 8,
            margin: EdgeInsets.only(right: i == widget.totalLevel - 1 ? 0 : 4),
            decoration: BoxDecoration(
              color: warna,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }

  Widget _barWaktu() {
    final waktu = _waktu!;
    final total = _batas!;

    return AnimatedBuilder(
      animation: waktu,
      builder: (_, __) {
        var sisa = (total * (1 - waktu.value)).ceil();
        if (sisa < 0) sisa = 0;
        if (sisa > total) sisa = total;
        final menit = sisa ~/ 60;
        final detik = (sisa % 60).toString().padLeft(2, '0');

        return Row(
          children: [
            const Icon(Icons.timer_outlined, size: 14, color: _navy),
            const SizedBox(width: 4),
            Text(
              '$menit:$detik',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: 1 - waktu.value,
                  minHeight: 8,
                  backgroundColor: _pinkSoft,
                  valueColor: const AlwaysStoppedAnimation<Color>(_orangeMic),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _kartuSoal() {
    final warnaBentuk = _soal.bentuk == 'kata' ? _pinkCard : _orange;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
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
              _tag(_soal.bentukLabel, warnaBentuk),
              _tag('Lihat & ucapkan', _teal),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Lihat tulisan, lalu ucapkan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: _navy,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _soal.huruf,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.amiri(
              fontSize: 64,
              height: 1.4,
              color: const Color(0xFF231A4A),
            ),
          ),
          if (_soal.bagian.isNotEmpty) ...[
            const SizedBox(height: 10),
            _barisBagian(),
          ],
          if (_soal.caption.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              _soal.caption,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _navy,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _barisBagian() {
    return Row(
      textDirection: TextDirection.rtl,
      children: [
        for (int i = 0; i < _soal.bagian.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _kartuBagian(_soal.bagian[i])),
        ],
      ],
    );
  }

  Widget _kartuBagian(KuisBagian b) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: _lilacCard,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 44,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                b.huruf,
                textDirection: TextDirection.rtl,
                style: GoogleFonts.amiri(
                  fontSize: 34,
                  height: 1.4,
                  color: const Color(0xFF231A4A),
                ),
              ),
            ),
          ),
          Text(
            b.label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: _navy,
            ),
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
  Widget _kartuMic() {
    final mendengar = _fase == _Fase.mendengar;
    final bacaan = _soal.bacaan;

    return _kartu(
      warna: _yellow,
      mic: _mic(warna: mendengar ? _red : _orangeMic, denyut: mendengar),
      judul: mendengar ? 'Mendengarkan...' : 'Ketuk mikrofon, lalu ucapkan',
      sub: mendengar
          ? 'Ucapkan sekarang'
          : (bacaan != null ? 'Bacaan: $bacaan' : 'Ucapkan tulisan di atas'),
      tombol: _tombolKecil('♪ Dengar contoh', _dengarContoh),
    );
  }

  Widget _kartuCobaLagi() {
    return _kartu(
      warna: _pinkCard,
      mic: _mic(warna: _orangeMic),
      judul: 'Hampir! Coba lagi',
      sub: 'Dengar contoh dulu, lalu ucapkan lagi',
      tombol: _tombolKecil(
        'Ulangi',
        _mulaiMendengar,
        ikon: Icons.refresh_rounded,
      ),
    );
  }

  Widget _kartuHabis() {
    return _kartu(
      warna: _pinkCard,
      mic: _mic(warna: _orangeMic, onTap: _ulangiDariAwal),
      judul: 'Waktu habis!',
      sub: 'Tidak apa-apa, coba lagi ya',
      tombol: _tombolKecil(
        'Coba lagi',
        _ulangiDariAwal,
        ikon: Icons.refresh_rounded,
      ),
    );
  }

  Widget _kartuIzin() {
    return _kartu(
      warna: Colors.white,
      mic: _mic(
          warna: _grayMic,
          onTap: () {
            setState(() => _izinMic = _demoIzinDiberikan);
            if (_izinMic) _mulaiMendengar();
          }),
      judul: 'Izinkan akses mikrofon',
      sub: 'Aplikasi butuh mikrofon untuk mendengarkan bacaanmu',
      tombol: _tombolKecil('Buka pengaturan', _bukaPengaturan),
    );
  }

  Widget _kartuBenar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 28),
      decoration: BoxDecoration(
        color: _greenCard,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Container(
            width: 104,
            height: 104,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: _greenDark,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 60,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Bunyinya tepat!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: _navy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _bintang > 0
                ? 'Hebat! Kamu dapat 1 bintang'
                : 'Hebat! Ucapanmu sudah benar',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _navy,
            ),
          ),
          const SizedBox(height: 16),
          _tombolKecil('Lanjut', () => Navigator.pop(context, true)),
        ],
      ),
    );
  }

  Widget _kartu({
    required Color warna,
    required Widget mic,
    required String judul,
    required String sub,
    required Widget tombol,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 22),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          mic,
          const SizedBox(height: 10),
          Text(
            judul,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: _navy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            sub,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _navy,
            ),
          ),
          const SizedBox(height: 14),
          tombol,
        ],
      ),
    );
  }

  Widget _tombolKecil(String teks, VoidCallback onTap, {IconData? ikon}) {
    return SizedBox(
      height: 36,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: _purple,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ikon != null) ...[
              Icon(ikon, size: 14),
              const SizedBox(width: 6),
            ],
            Text(
              teks,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mic({
    required Color warna,
    bool denyut = false,
    VoidCallback? onTap,
  }) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) {
        final t = denyut ? _pulse.value : 0.0;
        final ring = 104.0 + 14 * t;
        return GestureDetector(
          onTap: onTap ?? _tapMic,
          child: SizedBox(
            width: 124,
            height: 124,
            child: Center(
              child: Container(
                width: denyut ? ring : 96,
                height: denyut ? ring : 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: denyut ? _orange.withValues(alpha: 0.45) : warna,
                ),
                child: Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: warna,
                    ),
                    child: const Icon(
                      Icons.mic_rounded,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}