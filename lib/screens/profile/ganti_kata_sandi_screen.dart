import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_session.dart';

/// Halaman Ganti / Buat kata sandi.
class GantiKataSandiScreen extends StatefulWidget {
  const GantiKataSandiScreen({super.key});

  @override
  State<GantiKataSandiScreen> createState() => _GantiKataSandiScreenState();
}

class _GantiKataSandiScreenState extends State<GantiKataSandiScreen> {
  static const Color _bg = Color(0xFFFFF3D6);
  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _label = Color(0xFF6B6490);
  static const Color _purple = Color(0xFF4A2BB8);
  static const Color _border = Color(0xFFE3DDF0);
  static const Color _error = Color(0xFFE02F2F);
  static const int _minPanjang = 8;

  final _lamaCtrl = TextEditingController();
  final _baruCtrl = TextEditingController();
  final _ulangCtrl = TextEditingController();

  bool _lihatLama = false;
  bool _lihatBaru = false;
  bool _lihatUlang = false;
  bool _sudahCoba = false;
  bool _loading = false;
  bool _cekStatus = true;
  bool _hasPassword = true;

  @override
  void initState() {
    super.initState();
    for (final c in [_lamaCtrl, _baruCtrl, _ulangCtrl]) {
      c.addListener(_onFieldChanged);
    }
    _muatStatusPassword();
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final c in [_lamaCtrl, _baruCtrl, _ulangCtrl]) {
      c.removeListener(_onFieldChanged);
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _muatStatusPassword() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? ApiSession.accessToken;
      if (token.isEmpty) return;

      final response = await http.get(
        Uri.parse('${ApiSession.baseUrl}/users/me'),
        headers: ApiSession.headers(token: token),
      );

      if (!mounted || response.statusCode != 200) return;

      final decoded = jsonDecode(response.body);
      Map? user;
      if (decoded is Map) {
        if (decoded['user'] is Map) {
          user = decoded['user'] as Map;
        } else if (decoded['data'] is Map) {
          user = decoded['data'] as Map;
        } else {
          user = decoded;
        }
      }

      if (user != null && user['hasPassword'] is bool) {
        setState(() {
          _hasPassword = user!['hasPassword'] as bool;
        });
      }
    } catch (_) {
      // Biarkan default true jika gagal memuat status
    } finally {
      if (mounted) setState(() => _cekStatus = false);
    }
  }

  String? get _errLama {
    if (!_hasPassword) return null;
    return _sudahCoba && _lamaCtrl.text.isEmpty
        ? 'Isi kata sandi lama dulu ya.'
        : null;
  }

  String? get _errBaru {
    if (!_sudahCoba) return null;
    if (_baruCtrl.text.length < _minPanjang) {
      return 'Kata sandi minimal $_minPanjang karakter.';
    }
    if (_hasPassword && _baruCtrl.text == _lamaCtrl.text) {
      return 'Kata sandi baru tidak boleh sama dengan kata sandi lama.';
    }
    return null;
  }

  String? get _errUlang {
    final belumSama = _ulangCtrl.text != _baruCtrl.text;
    if (_ulangCtrl.text.isNotEmpty && belumSama) {
      return 'Kata sandi belum sama. Coba lagi ya.';
    }
    if (_sudahCoba && belumSama) {
      return 'Kata sandi belum sama. Coba lagi ya.';
    }
    return null;
  }

  Future<void> _simpan() async {
    if (_loading || _cekStatus) return;
    setState(() => _sudahCoba = true);

    final lamaValid = !_hasPassword || _lamaCtrl.text.isNotEmpty;
    final bedaLama = !_hasPassword || _baruCtrl.text != _lamaCtrl.text;
    final valid = lamaValid &&
        _baruCtrl.text.length >= _minPanjang &&
        bedaLama &&
        _ulangCtrl.text == _baruCtrl.text;
    if (!valid) return;

    setState(() => _loading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? ApiSession.accessToken;

      if (token.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi login habis, silakan masuk ulang'),
          ),
        );
        return;
      }

      final Map<String, dynamic> payload = {
        'newPassword': _baruCtrl.text,
      };
      if (_hasPassword) {
        payload['oldPassword'] = _lamaCtrl.text;
      }

      final response = await http.post(
        Uri.parse('${ApiSession.baseUrl}/auth/change-password'),
        headers: ApiSession.headers(token: token),
        body: jsonEncode(payload),
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        final suksesMsg = _hasPassword
            ? 'Kata sandi berhasil diganti'
            : 'Kata sandi berhasil dibuat';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(suksesMsg)),
        );
        Navigator.pop(context, true);
      } else {
        String pesan = _hasPassword
            ? 'Gagal mengganti kata sandi'
            : 'Gagal membuat kata sandi';
        try {
          final body = jsonDecode(response.body);
          if (body is Map) {
            final msg = body['message'];
            if (msg is List && msg.isNotEmpty) {
              pesan = msg.first.toString();
            } else if (msg is String && msg.isNotEmpty) {
              pesan = msg;
            }
          }
        } catch (_) {}

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(pesan), backgroundColor: _error),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tidak dapat terhubung ke server: $e'),
          backgroundColor: _error,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final judul = _hasPassword ? 'Ganti kata sandi' : 'Buat kata sandi';
    final labelTombol = _loading
        ? 'Menyimpan...'
        : (_hasPassword ? 'Simpan sandi baru' : 'Buat kata sandi');

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      judul,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_cekStatus)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    child: LinearProgressIndicator(
                      minHeight: 3,
                      color: _purple,
                      backgroundColor: Colors.white,
                    ),
                  ),
                )
              else
                const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!_cekStatus && !_hasPassword) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: _border),
                          ),
                          child: const Text(
                            'Akun ini masuk menggunakan Google dan belum memiliki kata sandi. Kamu bisa langsung membuat kata sandi baru.',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _label,
                            ),
                          ),
                        ),
                      ],
                      if (_hasPassword) ...[
                        _field(
                          label: 'Kata sandi lama',
                          controller: _lamaCtrl,
                          lihat: _lihatLama,
                          onToggle: () =>
                              setState(() => _lihatLama = !_lihatLama),
                          error: _errLama,
                        ),
                        const SizedBox(height: 16),
                      ],
                      _field(
                        label: 'Kata sandi baru',
                        controller: _baruCtrl,
                        lihat: _lihatBaru,
                        onToggle: () =>
                            setState(() => _lihatBaru = !_lihatBaru),
                        error: _errBaru,
                        helper: 'Minimal $_minPanjang karakter',
                      ),
                      const SizedBox(height: 16),
                      _field(
                        label: 'Ulangi kata sandi baru',
                        controller: _ulangCtrl,
                        lihat: _lihatUlang,
                        onToggle: () =>
                            setState(() => _lihatUlang = !_lihatUlang),
                        error: _errUlang,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (_loading || _cekStatus) ? null : _simpan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _purple,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFB9AEE0),
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    labelTombol,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required bool lihat,
    required VoidCallback onToggle,
    String? error,
    String? helper,
  }) {
    final adaError = error != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: _navy,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: !lihat,
          enableSuggestions: false,
          autocorrect: false,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: _navy,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            suffixIcon: IconButton(
              onPressed: onToggle,
              icon: Icon(
                lihat
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: _navy,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: adaError ? _error : _border,
                width: adaError ? 1.5 : 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: adaError ? _error : _purple,
                width: 1.5,
              ),
            ),
          ),
        ),
        if (adaError) ...[
          const SizedBox(height: 6),
          Text(
            error,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: _error,
            ),
          ),
        ] else if (helper != null) ...[
          const SizedBox(height: 6),
          Text(
            helper,
            style: const TextStyle(fontSize: 10, color: _label),
          ),
        ],
      ],
    );
  }
}