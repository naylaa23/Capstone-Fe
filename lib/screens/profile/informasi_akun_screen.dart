import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_session.dart';

class InformasiAkunScreen extends StatefulWidget {
  const InformasiAkunScreen({super.key});

  @override
  State<InformasiAkunScreen> createState() => _InformasiAkunScreenState();
}

class _InformasiAkunScreenState extends State<InformasiAkunScreen> {
  static const Color _bg = Color(0xFFFFF3D6);
  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _label = Color(0xFF6B6490);
  static const Color _green = Color(0xFF1E9E5A);
  static const Color _divider = Color(0xFFEDE9F5);

  String _namaPanggilan = 'Pengguna';
  String _emailOrangTua = '-';
  bool _emailTerverifikasi = true;
  String _masukDengan = 'Email dan kata sandi';
  String _bergabungSejak = '-';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muatInformasiAkun();
  }

  Future<void> _muatInformasiAkun() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token') ?? ApiSession.accessToken;
    final cachedName = prefs.getString('user_name') ?? ApiSession.userName;
    final cachedEmail = prefs.getString('user_email') ?? '-';

    if (mounted) {
      setState(() {
        _namaPanggilan = cachedName.isNotEmpty ? cachedName : 'Pengguna';
        _emailOrangTua = cachedEmail;
      });
    }

    if (token.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('${ApiSession.baseUrl}/users/me'),
        headers: ApiSession.headers(token: token),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final Map<String, dynamic> user = decoded is Map<String, dynamic>
            ? (decoded['user'] as Map<String, dynamic>? ??
                decoded['data'] as Map<String, dynamic>? ??
                decoded)
            : {};

        final fullName =
            (user['fullName'] ?? user['full_name'] ?? _namaPanggilan).toString();
        final email = (user['email'] ?? _emailOrangTua).toString();
        final verifiedRaw =
            user['isEmailVerified'] ?? user['is_email_verified'];
        final isVerified =
            verifiedRaw is bool ? verifiedRaw : _emailTerverifikasi;

        final googleId = (user['googleId'] ?? user['google_id'])?.toString();
        final hasGoogle = user['hasGoogle'] == true ||
            (googleId != null && googleId.isNotEmpty);
        final hasPassword = user['hasPassword'] == true ||
            (user['passwordHash'] != null &&
                user['passwordHash'].toString().isNotEmpty);

        String metodeMasuk = 'Email dan kata sandi';
        if (hasGoogle && hasPassword) {
          metodeMasuk = 'Google dan kata sandi';
        } else if (hasGoogle) {
          metodeMasuk = 'Google';
        }

        final rawCreatedAt =
            (user['createdAt'] ?? user['created_at'])?.toString();
        final tanggalGabung = _formatTanggalIndonesia(rawCreatedAt);

        await prefs.setString('user_name', fullName);
        await prefs.setString('user_email', email);
        ApiSession.userName = fullName;

        if (!mounted) return;
        setState(() {
          _namaPanggilan = fullName;
          _emailOrangTua = email;
          _emailTerverifikasi = isVerified;
          _masukDengan = metodeMasuk;
          if (tanggalGabung != null) {
            _bergabungSejak = tanggalGabung;
          }
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _formatTanggalIndonesia(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return null;
    final dt = DateTime.tryParse(isoDate)?.toLocal();
    if (dt == null) return null;

    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${dt.day} ${bulan[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: tombol kembali + judul
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        size: 26,
                        color: _navy,
                      ),
                    ),
                  ),
                  const SizedBox(width: 17),
                  const Expanded(
                    child: Text(
                      'Informasi akun',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (_loading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    child: LinearProgressIndicator(
                      minHeight: 3,
                      color: _navy,
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),

              // Kartu informasi
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    _row('Nama panggilan', _namaPanggilan),
                    _line(),
                    _row('Email orang tua', _emailOrangTua),
                    _line(),
                    _row(
                      'Status email',
                      _emailTerverifikasi
                          ? 'Terverifikasi'
                          : 'Belum verifikasi',
                      valueColor: _emailTerverifikasi ? _green : Colors.red,
                    ),
                    _line(),
                    _row('Masuk dengan', _masukDengan),
                    _line(),
                    _row('Bergabung sejak', _bergabungSejak),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {Color valueColor = _navy}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _label,
            ),
          ),
          const SizedBox(width: 17),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line() => const Divider(height: 1, thickness: 1, color: _divider);
}