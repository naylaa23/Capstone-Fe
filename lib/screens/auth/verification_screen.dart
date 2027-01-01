import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_session.dart';
import 'account_created_screen.dart';
import 'new_password_screen.dart';

class VerificationScreen extends StatefulWidget {
  final String email;
  final String nama;
  final bool resetSandi;
  final bool startCooldown;

  const VerificationScreen({
    super.key,
    required this.email,
    this.nama = '',
    this.resetSandi = false,
    this.startCooldown = true,
  });

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  static const _green = Color(0xFF22C55E);
  static const _greenLight = Color(0xFF4ADE80);
  static const _navy = Color(0xFF2A1B6B);
  static const _red = Color(0xFFE53935);

  // Fallback sementara hanya untuk alur resetSandi (endpoint backend belum tersedia)
  static const _kodeDemoReset = '3156';
  static const _cooldownSeconds = 60;

  final _controllers = List.generate(4, (_) => TextEditingController());
  final _nodes = List.generate(4, (_) => FocusNode());

  bool _error = false;
  String? _errorMessage;
  bool _verifying = false;
  bool _resending = false;
  int _resendSeconds = 0;
  Timer? _cooldownTimer;

  String get _code => _controllers.map((c) => c.text).join();
  bool get _complete => _code.length == 4;

  Map<String, String> get _publicJsonHeaders => const {
        'Content-Type': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      };

  @override
  void initState() {
    super.initState();
    if (!widget.resetSandi && widget.startCooldown) {
      _startCooldown(_cooldownSeconds);
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _startCooldown([int seconds = _cooldownSeconds]) {
    _cooldownTimer?.cancel();
    if (seconds <= 0) {
      if (mounted) setState(() => _resendSeconds = 0);
      return;
    }

    if (mounted) {
      setState(() => _resendSeconds = seconds);
    } else {
      _resendSeconds = seconds;
    }

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  Map<String, dynamic> _tryDecodeMap(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return {};
  }

  String _extractErrorMessage(String body, String fallback) {
    final data = _tryDecodeMap(body);
    final raw = data['message'];
    if (raw is List && raw.isNotEmpty) return raw.first.toString();
    if (raw != null && raw.toString().trim().isNotEmpty) {
      return raw.toString().trim();
    }
    return fallback;
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? _red : _green,
        ),
      );
  }

  Future<String> _simpanSesi(Map<String, dynamic> data) async {
    final Map<String, dynamic> userMap = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : {};
    final String userId = userMap['id']?.toString() ?? '';
    final String fallbackName =
        widget.nama.trim().isNotEmpty ? widget.nama.trim() : 'Pengguna';
    final String userName = (userMap['fullName']?.toString().trim().isNotEmpty ??
            false)
        ? userMap['fullName'].toString().trim()
        : fallbackName;
    final String userEmail = userMap['email']?.toString() ?? widget.email.trim();
    final String rawAvatar = userMap['avatarUrl']?.toString().trim() ?? '';
    final String token =
        (data['accessToken'] ?? data['access_token'] ?? '').toString();

    ApiSession.accessToken = token;
    ApiSession.userName = userName;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', token);
    await prefs.setString('user_id', userId);
    await prefs.setString('user_name', userName);
    await prefs.setString('user_email', userEmail);

    if (rawAvatar.isNotEmpty) {
      if (rawAvatar.startsWith('assets/')) {
        await prefs.setString('avatar_asset', rawAvatar);
        await prefs.remove('avatar_url');
      } else {
        final resolved = ApiSession.resolveAssetUrl(rawAvatar);
        if (resolved != null) {
          await prefs.setString('avatar_url', resolved);
          await prefs.remove('avatar_asset');
        }
      }
    } else {
      await prefs.remove('avatar_url');
      await prefs.remove('avatar_asset');
    }

    return userName;
  }

  void _onChanged(int i, String v) {
    if (v.isNotEmpty && i < 3) _nodes[i + 1].requestFocus();
    if (v.isEmpty && i > 0) _nodes[i - 1].requestFocus();
    if (_error || _errorMessage != null) {
      _error = false;
      _errorMessage = null;
    }
    setState(() {});
  }

  Future<void> _verify() async {
    if (_verifying || _resending || !_complete) return;

    // Alur lupa sandi masih menunggu endpoint reset password di backend
    if (widget.resetSandi) {
      if (_code != _kodeDemoReset) {
        setState(() {
          _error = true;
          _errorMessage = 'Kode salah. Cek email lagi atau kirim ulang kode.';
        });
        return;
      }
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const NewPasswordScreen()),
      );
      return;
    }

    setState(() {
      _verifying = true;
      _error = false;
      _errorMessage = null;
    });

    try {
      final response = await http
          .post(
            Uri.parse('${ApiSession.baseUrl}/auth/verify-otp'),
            headers: _publicJsonHeaders,
            body: jsonEncode({
              'email': widget.email.trim(),
              'otpCode': _code,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = _tryDecodeMap(response.body);
        final savedName = await _simpanSesi(data);
        if (!mounted) return;
        setState(() => _verifying = false);

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => AccountCreatedScreen(nama: savedName),
          ),
          (route) => false,
        );
      } else {
        final errorMsg = _extractErrorMessage(
          response.body,
          'Kode salah. Cek email lagi atau kirim ulang kode.',
        );
        debugPrint(
          'VERIFY_OTP_FAILED: ${response.statusCode}${response.body}',
        );
        setState(() {
          _verifying = false;
          _error = true;
          _errorMessage = errorMsg;
        });
      }
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _verifying = false;
        _error = true;
        _errorMessage = 'Koneksi ke server melebihi batas waktu. Coba lagi ya.';
      });
    } catch (e) {
      debugPrint('VERIFY_OTP_ERROR: $e');
      if (!mounted) return;
      setState(() {
        _verifying = false;
        _error = true;
        _errorMessage = 'Gagal terhubung ke server. Periksa koneksi internetmu.';
      });
    }
  }

  Future<void> _resend() async {
    if (_resending || _verifying || _resendSeconds > 0) return;

    if (widget.resetSandi) {
      _showSnack(
        'Fitur kirim ulang kode reset sandi belum terhubung ke server.',
        isError: true,
      );
      return;
    }

    setState(() {
      _resending = true;
      _error = false;
      _errorMessage = null;
    });

    try {
      final response = await http
          .post(
            Uri.parse('${ApiSession.baseUrl}/auth/resend-otp'),
            headers: _publicJsonHeaders,
            body: jsonEncode({
              'email': widget.email.trim(),
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = _tryDecodeMap(response.body);
        final msg = data['message']?.toString().trim();

        for (final c in _controllers) {
          c.clear();
        }
        setState(() => _resending = false);
        _nodes[0].requestFocus();
        _startCooldown(_cooldownSeconds);

        _showSnack(
          (msg != null && msg.isNotEmpty)
              ? msg
              : 'Kode verifikasi baru telah dikirim ke email kamu.',
        );
      } else {
        final errorMsg = _extractErrorMessage(
          response.body,
          'Gagal mengirim ulang kode (${response.statusCode}).',
        );
        debugPrint(
          'RESEND_OTP_FAILED: ${response.statusCode}${response.body}',
        );
        setState(() => _resending = false);

        final waitMatch = RegExp(r'(\d+)\s*detik').firstMatch(errorMsg);
        if (waitMatch != null) {
          final waitSec = int.tryParse(waitMatch.group(1) ?? '');
          if (waitSec != null && waitSec > 0) {
            _startCooldown(waitSec);
          }
        }

        _showSnack(errorMsg, isError: true);
      }
    } on TimeoutException {
      if (!mounted) return;
      setState(() => _resending = false);
      _showSnack(
        'Koneksi ke server melebihi batas waktu. Coba lagi beberapa saat.',
        isError: true,
      );
    } catch (e) {
      debugPrint('RESEND_OTP_ERROR: $e');
      if (!mounted) return;
      setState(() => _resending = false);
      _showSnack('Gagal terhubung ke server: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final petunjuk = widget.resetSandi
        ? '.\nMasukkan 4 digit kode untuk membuat sandi baru.'
        : '.\nMasukkan 4 digit kode untuk mengonfirmasi akunmu.';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tombol kembali
              InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F3F5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.chevron_left, size: 24),
                ),
              ),
              const SizedBox(height: 28),

              // Judul
              const Text(
                'Periksa emailmu',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 8),

              // Petunjuk
              Text.rich(
                TextSpan(
                  style: const TextStyle(
                      fontSize: 13, color: Colors.grey, height: 1.4),
                  children: [
                    const TextSpan(text: 'Kami telah mengirim kode ke '),
                    TextSpan(
                      text: widget.email,
                      style: const TextStyle(
                          color: Colors.black87, fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: petunjuk),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Kotak kode
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(4, _box),
              ),

              // Pesan error
              if (_error && _errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.error, size: 14, color: _red),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(fontSize: 11, color: _red),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),

              _verifyButton(),
              const SizedBox(height: 16),

              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Belum menerima email? ',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    if (_resending)
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _green,
                          ),
                        ),
                      )
                    else if (_resendSeconds > 0)
                      Text(
                        'Kirim ulang (${_resendSeconds}d)',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    else
                      GestureDetector(
                        onTap: _resend,
                        child: const Text(
                          'Kirim ulang',
                          style: TextStyle(
                            color: _green,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _box(int i) {
    return SizedBox(
      width: 70,
      height: 56,
      child: TextField(
        controller: _controllers[i],
        focusNode: _nodes[i],
        enabled: !_verifying,
        autofocus: i == 0,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        onChanged: (v) => _onChanged(i, v),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          filled: _error,
          fillColor: _error ? const Color(0xFFFEF2F2) : null,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: _error ? _red : const Color(0xFFE5E7EB),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: _error ? _red : _green,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _verifyButton() {
    final canTap = _complete && !_verifying && !_resending;
    return Opacity(
      opacity: (_complete || _verifying) ? 1 : 0.4,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [_greenLight, _green]),
          borderRadius: BorderRadius.circular(12),
          boxShadow: _complete
              ? const [
                  BoxShadow(
                    color: Color(0x4022C55E),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: canTap ? _verify : null,
            child: Center(
              child: _verifying
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Verifikasi kode',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}