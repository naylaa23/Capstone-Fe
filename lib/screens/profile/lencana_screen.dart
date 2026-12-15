import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_session.dart';

/// Satu lencana. [progres] (0.0 - 1.0) dipakai kalau belum didapat.
class _Lencana {
  final String code;
  final String judul;
  final String keterangan;
  final IconData ikon;
  final Color warnaKartu; // latar kartu saat sudah didapat
  final Color warnaIkon; // lingkaran ikon saat sudah didapat
  final bool didapat;
  final double progres;
  final String labelStatus; // teks kecil di bawah bar progres

  const _Lencana({
    required this.code,
    required this.judul,
    required this.keterangan,
    required this.ikon,
    required this.warnaKartu,
    required this.warnaIkon,
    required this.didapat,
    this.progres = 0,
    this.labelStatus = '',
  });

  factory _Lencana.fromJson(Map<String, dynamic> json) {
    final String code = json['code']?.toString() ?? '';
    final bool unlocked = json['unlocked'] == true;
    final double current = (json['current'] as num?)?.toDouble() ?? 0.0;
    final double target = (json['target'] as num?)?.toDouble() ?? 1.0;
    final double ratio =
        target > 0 ? (current / target).clamp(0.0, 1.0).toDouble() : 0.0;

    final _BadgeStyle style = _styleByCode(code, unlocked);

    return _Lencana(
      code: code,
      judul: json['title']?.toString() ?? 'Lencana',
      keterangan: json['description']?.toString() ?? '',
      ikon: style.ikon,
      warnaKartu: style.warnaKartu,
      warnaIkon: style.warnaIkon,
      didapat: unlocked,
      progres: ratio,
      labelStatus: _labelStatus(code, current, target, ratio),
    );
  }

  // Teks di bawah bar progres: "Belum dimulai", "Baru dimulai",
  // atau "Level 2 dari 3" untuk lencana Ahli.
  static String _labelStatus(
    String code,
    double current,
    double target,
    double ratio,
  ) {
    if (current <= 0) return 'Belum dimulai';
    if (code.toUpperCase().contains('AHLI')) {
      return 'Level ${current.toInt()} dari ${target.toInt()}';
    }
    if (ratio < 0.3) return 'Baru dimulai';
    return '${current.toInt()} dari ${target.toInt()}';
  }

  // Warna dan ikon dipilih dari kata kunci pada code lencana.
  static _BadgeStyle _styleByCode(String code, bool unlocked) {
    if (!unlocked) {
      return const _BadgeStyle(
        ikon: Icons.lock_outline_rounded,
        warnaKartu: LencanaScreen._kunciBg,
        warnaIkon: LencanaScreen._kunciIkonBg,
      );
    }

    final String c = code.toUpperCase();

    if (c == 'PEMBACA_PEMULA' || (c.contains('IQRO') && c.contains('1'))) {
      return const _BadgeStyle(
        ikon: Icons.menu_book_rounded,
        warnaKartu: Color(0xFFFFE0C2),
        warnaIkon: Color(0xFFFF9A4D),
      );
    }
    if (c.contains('IQRO') && c.contains('2')) {
      return const _BadgeStyle(
        ikon: Icons.menu_book_rounded,
        warnaKartu: Color(0xFFD3E9FF),
        warnaIkon: Color(0xFF4C9BF0),
      );
    }
    if (c.contains('TULIS')) {
      return const _BadgeStyle(
        ikon: Icons.edit_rounded,
        warnaKartu: Color(0xFFCDF2DD),
        warnaIkon: Color(0xFF4CD787),
      );
    }
    if (c.contains('BINTANG')) {
      return const _BadgeStyle(
        ikon: Icons.star_rounded,
        warnaKartu: Color(0xFFFFE9A8),
        warnaIkon: Color(0xFFFFC21F),
      );
    }
    if (c.contains('AWAL')) {
      return const _BadgeStyle(
        ikon: Icons.spellcheck_rounded,
        warnaKartu: Color(0xFFE3D7FF),
        warnaIkon: Color(0xFF8B5CF6),
      );
    }
    if (c.contains('TENGAH')) {
      return const _BadgeStyle(
        ikon: Icons.translate_rounded,
        warnaKartu: Color(0xFFBAE6FD),
        warnaIkon: Color(0xFF0EA5E9),
      );
    }
    if (c.contains('AKHIR')) {
      return const _BadgeStyle(
        ikon: Icons.flag_rounded,
        warnaKartu: Color(0xFFFFD6E6),
        warnaIkon: Color(0xFFF86FA8),
      );
    }
    if (c.contains('MENYAMBUNG')) {
      return const _BadgeStyle(
        ikon: Icons.link_rounded,
        warnaKartu: Color(0xFFFED7AA),
        warnaIkon: Color(0xFFF97316),
      );
    }

    return const _BadgeStyle(
      ikon: Icons.verified_rounded,
      warnaKartu: Color(0xFFCDF2DD),
      warnaIkon: Color(0xFF3CC47C),
    );
  }
}

class _BadgeStyle {
  final IconData ikon;
  final Color warnaKartu;
  final Color warnaIkon;

  const _BadgeStyle({
    required this.ikon,
    required this.warnaKartu,
    required this.warnaIkon,
  });
}

/// Layar daftar lencana (pencapaian) anak.
class LencanaScreen extends StatefulWidget {
  const LencanaScreen({super.key});

  static const Color _background = Color(0xFFFFF3D6);
  static const Color _navy = Color(0xFF231A4A);
  static const Color _abuTeks = Color(0xFF7A7595);
  static const Color _hijauTeks = Color(0xFF1E9E4A);

  // Bar progres dan teks status (ungu)
  static const Color _barIsi = Color(0xFFA78BFA);
  static const Color _labelUngu = Color(0xFF7C6BC4);

  // Warna kartu yang masih terkunci
  static const Color _kunciBg = Color(0xFFEFEBFA);
  static const Color _kunciIkonBg = Color(0xFFD6D0EC);
  static const Color _kunciIkon = Color(0xFF6B5FA8);
  static const Color _kunciJudul = Color(0xFF7A72A6);
  static const Color _bar = Color(0xFFE1DBF2);

  @override
  State<LencanaScreen> createState() => _LencanaScreenState();
}

class _LencanaScreenState extends State<LencanaScreen> {
  // Samakan baseUrl dengan login_screen.dart
  // Chrome/Web: http://localhost:3000/api | Emulator: http://10.0.2.2:3000/api | HP Fisik: http://<IP_LAPTOP>:3000/api
  static const String _baseUrl = 'http://localhost:3000/api';

  List<_Lencana> _daftar = [];
  int _unlockedCount = 0;
  int _totalCount = 7;
  bool _loading = true;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _fetchBadges();
  }

  Future<void> _fetchBadges() async {
    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? ApiSession.accessToken;

      final response = await http.get(
        Uri.parse('$_baseUrl/users/me/badges'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> rawItems = data['items'] ?? [];

        setState(() {
          _unlockedCount = (data['unlockedCount'] as num?)?.toInt() ?? 0;
          _totalCount = (data['totalCount'] as num?)?.toInt() ?? rawItems.length;
          _daftar = rawItems
              .map((item) => _Lencana.fromJson(item as Map<String, dynamic>))
              .toList();
          _loading = false;
        });
      } else {
        setState(() {
          _errorMsg = 'Gagal memuat lencana (${response.statusCode})';
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMsg = 'Tidak dapat terhubung ke server: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LencanaScreen._background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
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
                        child: Icon(
                          Icons.chevron_left,
                          size: 26,
                          color: LencanaScreen._navy,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Text(
                    'Lencana',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: LencanaScreen._navy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Text(
                '$_unlockedCount dari $_totalCount lencana didapat',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: LencanaScreen._abuTeks,
                ),
              ),
              const SizedBox(height: 12),

              // Konten utama
              Expanded(
                child: _buildBody(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: LencanaScreen._navy),
      );
    }

    if (_errorMsg != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMsg!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: LencanaScreen._abuTeks,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _fetchBadges,
              style: ElevatedButton.styleFrom(
                backgroundColor: LencanaScreen._navy,
                foregroundColor: Colors.white,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchBadges,
      color: LencanaScreen._navy,
      child: GridView.builder(
        padding: EdgeInsets.zero,
        physics: const AlwaysScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 156, // tinggi kartu tetap
        ),
        itemCount: _daftar.length,
        itemBuilder: (_, i) => _kartu(_daftar[i]),
      ),
    );
  }

  Widget _kartu(_Lencana l) {
    final aktif = l.didapat;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
      decoration: BoxDecoration(
        color: l.warnaKartu,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          // Lingkaran ikon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: l.warnaIkon,
              shape: BoxShape.circle,
            ),
            child: Icon(
              l.ikon,
              size: 24,
              color: aktif ? Colors.white : LencanaScreen._kunciIkon,
            ),
          ),
          const SizedBox(height: 8),

          // Judul (tinggi tetap 2 baris supaya semua kartu sejajar)
          SizedBox(
            height: 30,
            child: Center(
              child: Text(
                l.judul,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                  color:
                      aktif ? LencanaScreen._navy : LencanaScreen._kunciJudul,
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),

          // Keterangan
          Text(
            l.keterangan,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9,
              height: 1.3,
              fontWeight: FontWeight.w500,
              color: LencanaScreen._abuTeks,
            ),
          ),

          const Spacer(),

          // Status: "Didapat" atau bar progres + teks status
          if (aktif)
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_rounded,
                  size: 14,
                  color: LencanaScreen._hijauTeks,
                ),
                SizedBox(width: 4),
                Text(
                  'Didapat',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: LencanaScreen._hijauTeks,
                  ),
                ),
              ],
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: l.progres,
                      minHeight: 6,
                      backgroundColor: LencanaScreen._bar,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        LencanaScreen._barIsi,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.labelStatus,
                    style: const TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                      color: LencanaScreen._labelUngu,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}