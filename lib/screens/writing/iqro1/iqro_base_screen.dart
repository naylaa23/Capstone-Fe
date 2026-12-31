import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/api_session.dart';
import '../../profile/lencana_trigger.dart';
import '../iqro2/iqro_router_screen.dart';
import 'iqro_audio.dart';
import 'iqro_halaman_screen.dart';
import 'iqro_kartu_screen.dart';
import 'iqro_router_screen.dart';

// Supaya file iqroN_screen.dart cukup mengimpor file ini.
export 'iqro_halaman_screen.dart';

/// Tampilan layar halaman Iqro, dipakai oleh semua halaman.
/// [data] = null berarti isi halaman belum tersedia.
class IqroHalamanView extends StatefulWidget {
  final int jilid;
  final int halaman;
  final int totalHalaman;
  final IqroHalaman? data;

  const IqroHalamanView({
    super.key,
    required this.halaman,
    required this.data,
    this.jilid = 1,
    this.totalHalaman = 30,
  });

  @override
  State<IqroHalamanView> createState() => _IqroHalamanViewState();
}

class _IqroHalamanViewState extends State<IqroHalamanView> {
  // Samakan baseUrl dengan login_screen.dart
  // Chrome/Web: https://qalamku.strkom.id/api | Emulator: http://10.0.2.2:3000/api | HP Fisik: http://<IP_LAPTOP>:3000/api
  static const String _baseUrl = 'https://qalamku.strkom.id/api';

  static const Color _background = Color(0xFFFFF3D6);
  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _purple = Color(0xFF6C3FD6);
  static const Color _blue = Color(0xFF2F80ED);
  static const Color _yellow = Color(0xFFFFC83A);
  static const Color _green = Color(0xFF1FA64A);

  /// false = kotak berwarna tetap sampai balok lain diketuk (enak untuk tes).
  /// true  = kotak hilang begitu audionya selesai.
  static const bool _hapusPenandaSetelahSelesai = false;

  /// true = tampilkan nama file audio yang dicari di bawah layar saat balok
  /// diketuk (untuk mencocokkan dengan isi folder). Ubah ke false kalau
  /// sudah selesai mengecek.
  static const bool _tampilkanNamaFile = false;

  final FlutterTts _tts = FlutterTts();
  final IqroAudio _audio = IqroAudio();
  StreamSubscription<void>? _selesaiSub;

  /// Balok yang sedang diputar: (nomor baris, nomor balok).
  (int, int)? _balokAktif;

  bool _selesai = false;
  bool _saving = false;
  int? _serverPageId;

  bool get _adaSebelumnya => widget.halaman > 1;
  bool get _adaBerikutnya => widget.halaman < widget.totalHalaman;

  @override
  void initState() {
    super.initState();
    _syncPageFromServer();

    // Penanda balok dihapus saat audionya selesai (kalau diaktifkan)
    _selesaiSub = _audio.selesai.listen((_) {
      if (mounted && _hapusPenandaSetelahSelesai) {
        setState(() => _balokAktif = null);
      }
    });
  }

  Future<String> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token') ?? ApiSession.accessToken;
  }

  Future<int?> _syncPageFromServer() async {
    try {
      final token = await _getToken();
      if (token.isEmpty) return null;

      final response = await http.get(
        Uri.parse(
            '$_baseUrl/reading/jilids/${widget.jilid}/pages/${widget.halaman}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      if (!mounted) return null;

      if (response.statusCode == 200) {
        final Map data = jsonDecode(response.body) as Map;
        final int? pageId = (data['id'] as num?)?.toInt();
        final bool isCompleted = data['isCompleted'] == true;

        setState(() {
          _serverPageId = pageId;
          _selesai = isCompleted;
        });
        return pageId;
      }
    } catch (e) {
      debugPrint('ERROR _syncPageFromServer: $e');
    }
    return null;
  }

  @override
  void dispose() {
    _selesaiSub?.cancel();
    _tts.stop();
    _audio.dispose();
    super.dispose();
  }

  // Putar audio satu balok yang diketuk
  Future<void> _putarBalok(int baris, int balok) async {
    await _tts.stop();
    if (!mounted) return;
    setState(() => _balokAktif = (baris, balok));

    if (_tampilkanNamaFile) {
      final nama = _audio.path(
        jilid: widget.jilid,
        halaman: widget.halaman,
        baris: baris,
        balok: balok,
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(nama),
            duration: const Duration(seconds: 2),
          ),
        );
    }

    final ok = await _audio.putar(
      jilid: widget.jilid,
      halaman: widget.halaman,
      baris: baris,
      balok: balok,
    );

    if (!ok && mounted) {
      setState(() => _balokAktif = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Audio balok ini belum tersedia')),
      );
    }
  }

  Future<void> _dengar() async {
    final d = widget.data;
    if (d == null) return;

    try {
      await _audio.berhenti();
      if (mounted) setState(() => _balokAktif = null);
      await _tts.stop();
      await _tts.setLanguage('ar');
      await _tts.setSpeechRate(0.35);
      await _tts.speak(d.baris.expand((r) => r).join(' '));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Suara belum bisa diputar di perangkat ini'),
        ),
      );
    }
  }

  // Pindah ke halaman lain lewat router (tiap halaman = satu file).
  // Jilid 2 memakai router Jilid 2, selain itu memakai router Jilid 1.
  void _pindah(int arah) {
    _tts.stop();
    _audio.berhenti();

    final tujuan = widget.jilid == 2
        ? iqroJilid2Screen(widget.halaman + arah)
        : iqroHalamanScreen(widget.halaman + arah);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => tujuan),
    );
  }

  /// Dipanggil setelah halaman ditandai selesai. Kalau ini halaman terakhir
  /// jilid, tampilkan layar "Lencana Baru!" (sekali saja per jilid).
  Future<void> _tampilkanLencana() async {
    if (widget.halaman != widget.totalHalaman) return;
    if (!mounted) return;

    final jilid1 = widget.jilid == 1;

    _tts.stop();
    _audio.berhenti();

    final lanjut = await LencanaTrigger.bukaSekali(
      context: context,
      kunci: 'iqro${widget.jilid}_lancar',
      judul: 'Lancar Membaca Iqro ${widget.jilid}',
      keterangan: jilid1
          ? 'Kamu sudah menyelesaikan Iqro 1. Lanjut ke Iqro 2 ya!'
          : 'Kamu sudah menyelesaikan Iqro ${widget.jilid}. Hebat sekali!',
      teksTombol: jilid1 ? 'Lanjut belajar Iqro 2' : 'Kembali',
    );

    // Jilid 1: tombol "Lanjut" membuka Jilid 2 halaman 1
    if (lanjut && jilid1 && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => iqroJilid2Screen(1)),
      );
    }
  }

  Future<void> _tandaiSelesai() async {
    if (_saving) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);

    try {
      final token = await _getToken();
      if (token.isEmpty) {
        if (mounted) setState(() => _saving = false);
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Sesi login tidak ditemukan. Silakan login ulang.'),
          ),
        );
        return;
      }

      final int? pageId = _serverPageId ?? await _syncPageFromServer();
      if (pageId == null) {
        if (mounted) setState(() => _saving = false);
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Gagal menemukan data halaman di server.'),
          ),
        );
        return;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/reading/pages/$pageId/complete'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          _selesai = true;
          _saving = false;
        });
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Halaman ${widget.halaman} ditandai selesai & tersimpan ke akun.',
            ),
          ),
        );

        await _tampilkanLencana();
      } else {
        setState(() => _saving = false);
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menyimpan progres (${response.statusCode}).',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Error koneksi server: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            children: [
              _header(),
              const SizedBox(height: 14),
              _tombolDengarBacaan(),
              const SizedBox(height: 10),
              Text(
                'Halaman ${widget.halaman} dari ${widget.totalHalaman}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: IqroKartu(
                  data: widget.data,
                  tebal: widget.jilid == 2, // Jilid 2 pakai huruf tebal
                  balokAktif: _balokAktif,
                  onTapBalok: _putarBalok,
                ),
              ),
              const SizedBox(height: 12),
              _navigasi(),
              const SizedBox(height: 10),
              _tombolSelesai(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Navigator.maybePop(context),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.chevron_left, size: 26, color: _navy),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            'Jilid ${widget.jilid} · Halaman ${widget.halaman}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _purple,
            ),
          ),
        ),
      ],
    );
  }

  Widget _tombolDengarBacaan() {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton.icon(
        onPressed: widget.data == null ? null : _dengar,
        icon: const Icon(Icons.music_note_rounded, size: 18),
        label: const Text(
          'Dengar bacaan',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _blue,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _blue.withValues(alpha: 0.45),
          disabledForegroundColor: Colors.white70,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  // Sebelumnya, Dengar, Berikutnya
  Widget _navigasi() {
    return Row(
      children: [
        _tombol(
          'Sebelumnya',
          _yellow,
          _navy,
          _adaSebelumnya ? () => _pindah(-1) : null,
        ),
        const SizedBox(width: 10),
        _tombol(
          'Dengar',
          _purple,
          Colors.white,
          widget.data == null ? null : _dengar,
        ),
        const SizedBox(width: 10),
        _tombol(
          'Berikutnya',
          _yellow,
          _navy,
          _adaBerikutnya ? () => _pindah(1) : null,
        ),
      ],
    );
  }

  Widget _tombol(String teks, Color bg, Color fg, VoidCallback? onTap) {
    return Expanded(
      child: SizedBox(
        height: 44,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
            disabledBackgroundColor: bg.withValues(alpha: 0.45),
            disabledForegroundColor: fg.withValues(alpha: 0.6),
            elevation: 0,
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(
            teks,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }

  Widget _tombolSelesai() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _saving ? null : _tandaiSelesai,
        style: ElevatedButton.styleFrom(
          backgroundColor: _selesai ? const Color(0xFF168A3C) : _green,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          _saving
              ? 'Menyimpan...'
              : (_selesai ? 'Sudah selesai ✓' : 'Tandai selesai'),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
