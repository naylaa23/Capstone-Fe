import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_session.dart';
import '../dashboard/dashboard_screen.dart';
import 'login_screen.dart';
import 'verification_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const _green = Color(0xFF22C55E);
  static const _greenLight = Color(0xFF4ADE80);
  static const _red = Color(0xFFE53935);

  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  final _confirmC = TextEditingController();

  bool _hidePass = true;
  bool _hideConfirm = true;
  bool _loading = false;
  bool _googleLoading = false;

  String? _nameError;
  String? _emailError;
  String? _passError;
  String? _confirmError;

  late final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: const ['email', 'profile'],
    clientId: kIsWeb ? ApiSession.googleWebClientId : null,
    serverClientId: kIsWeb ? null : ApiSession.googleWebClientId,
  );

  @override
  void dispose() {
    _nameC.dispose();
    _emailC.dispose();
    _passC.dispose();
    _confirmC.dispose();
    super.dispose();
  }

  bool _isValidEmail(String e) {
    return RegExp(r'^[\w\.\-+]+@[\w\-]+(\.[\w\-]+)+$').hasMatch(e);
  }

  Map<String, String> get _publicJsonHeaders => const {
        'Content-Type': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      };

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

  Future<void> _simpanSesiDanMasuk(
    Map<String, dynamic> data,
    String fallbackEmail,
  ) async {
    final Map<String, dynamic> userMap = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : {};
    final String userId = userMap['id']?.toString() ?? '';
    final String userName = userMap['fullName']?.toString() ?? 'Pengguna';
    final String userEmail = userMap['email']?.toString() ?? fallbackEmail;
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
        }
      }
    } else {
      await prefs.remove('avatar_url');
    }

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => DashboardScreen(nama: userName),
      ),
      (route) => false,
    );
  }

  Future<void> _register() async {
    if (_loading || _googleLoading) return;

    final nama = _nameC.text.trim();
    final email = _emailC.text.trim();
    final pass = _passC.text;
    final confirm = _confirmC.text;

    String? nameErr;
    String? emailErr;
    String? passErr;
    String? confirmErr;

    if (nama.isEmpty) nameErr = 'Nama panggilan wajib diisi.';

    if (email.isEmpty) {
      emailErr = 'Email orang tua wajib diisi.';
    } else if (!_isValidEmail(email)) {
      emailErr = 'Format email belum benar. Contoh: nama@email.com.';
    }

    if (pass.isEmpty) {
      passErr = 'Kata sandi wajib diisi.';
    } else if (pass.length < 8) {
      passErr = 'Kata sandi minimal 8 karakter.';
    }

    if (confirm != pass) {
      confirmErr = 'Kata sandi belum sama. Coba lagi ya.';
    }

    setState(() {
      _nameError = nameErr;
      _emailError = emailErr;
      _passError = passErr;
      _confirmError = confirmErr;
    });

    if (nameErr != null ||
        emailErr != null ||
        passErr != null ||
        confirmErr != null) {
      return;
    }

    setState(() => _loading = true);

    try {
      final response = await http
          .post(
            Uri.parse('${ApiSession.baseUrl}/auth/register'),
            headers: _publicJsonHeaders,
            body: jsonEncode({
              'fullName': nama,
              'email': email,
              'password': pass,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = _tryDecodeMap(response.body);
        final msg = data['message']?.toString().trim();
        setState(() => _loading = false);

        if (msg != null && msg.isNotEmpty) {
          _showSnack(msg);
        }

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VerificationScreen(email: email, nama: nama),
          ),
        );
      } else {
        final errorMsg = _extractErrorMessage(
          response.body,
          'Pendaftaran gagal (${response.statusCode}). Coba lagi ya.',
        );
        debugPrint(
          'REGISTER_FAILED: ${response.statusCode} ${response.body}',
        );

        setState(() {
          _loading = false;
          if (errorMsg.toLowerCase().contains('email sudah terdaftar')) {
            _emailError = errorMsg;
          }
        });
        _showSnack(errorMsg, isError: true);
      }
    } on TimeoutException {
      if (!mounted) return;
      setState(() => _loading = false);
      _showSnack(
        'Koneksi ke server melebihi batas waktu. Periksa jaringan lalu coba lagi.',
        isError: true,
      );
    } catch (e) {
      debugPrint('REGISTER_ERROR: $e');
      if (!mounted) return;
      setState(() => _loading = false);
      _showSnack('Gagal terhubung ke server: $e', isError: true);
    }
  }

  Future<void> _loginWithGoogle() async {
    if (_loading || _googleLoading) return;

    if (ApiSession.googleWebClientId.startsWith('ISI_WEB_CLIENT_ID')) {
      _showSnack(
        'Isi ApiSession.googleWebClientId di lib/services/api_session.dart dulu ya.',
        isError: true,
      );
      return;
    }

    setState(() => _googleLoading = true);

    try {
      await _googleSignIn.signOut();
      final googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        if (mounted) setState(() => _googleLoading = false);
        return;
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null || idToken.isEmpty) {
        if (!mounted) return;
        setState(() => _googleLoading = false);
        _showSnack(
          'Token Google tidak ditemukan. Pastikan Web Client ID & SHA-1 sudah terdaftar di Google Cloud.',
          isError: true,
        );
        return;
      }

      final response = await http
          .post(
            Uri.parse('${ApiSession.baseUrl}/auth/google'),
            headers: _publicJsonHeaders,
            body: jsonEncode({'idToken': idToken}),
          )
          .timeout(const Duration(seconds: 20));

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = _tryDecodeMap(response.body);
        setState(() => _googleLoading = false);
        await _simpanSesiDanMasuk(data, googleUser.email);
      } else {
        final errorMsg = _extractErrorMessage(
          response.body,
          'Login Google gagal (${response.statusCode}).',
        );
        debugPrint(
          'GOOGLE_REGISTER_FAILED: ${response.statusCode} ${response.body}',
        );
        setState(() => _googleLoading = false);
        _showSnack(errorMsg, isError: true);
      }
    } on TimeoutException {
      if (!mounted) return;
      setState(() => _googleLoading = false);
      _showSnack('Koneksi ke server melebihi batas waktu.', isError: true);
    } catch (e) {
      debugPrint('GOOGLE_REGISTER_ERROR: $e');
      if (!mounted) return;
      setState(() => _googleLoading = false);
      _showSnack('Gagal masuk dengan Google: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final headerH = w * 0.85;
    const overlap = 24.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: SingleChildScrollView(
        child: Stack(
          children: [
            // Header (sama seperti layar login)
            Image.asset(
              'assets/images/login1.png',
              width: double.infinity,
              height: headerH,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: headerH,
                color: const Color(0xFFBFE3F5),
              ),
            ),
            Image.asset(
              'assets/images/login2.png',
              width: double.infinity,
              height: headerH,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: headerH,
                color: const Color(0xFFBFE3F5),
              ),
            ),

            // Kartu form
            Padding(
              padding: EdgeInsets.only(
                  top: headerH - overlap, left: 12, right: 12, bottom: 24),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _tabs(),
                    const SizedBox(height: 16),

                    // Nama panggilan anak
                    _label('Nama panggilan anak'),
                    const SizedBox(height: 6),
                    _field(
                      _nameC,
                      'Masukkan nama panggilan',
                      error: _nameError != null,
                      onChanged: (_) {
                        if (_nameError != null) {
                          setState(() => _nameError = null);
                        }
                      },
                    ),
                    if (_nameError != null) _errorText(_nameError!),
                    const SizedBox(height: 12),

                    // Email orang tua
                    _label('Email orang tua'),
                    const SizedBox(height: 6),
                    _field(
                      _emailC,
                      'nama@email.com',
                      keyboard: TextInputType.emailAddress,
                      error: _emailError != null,
                      onChanged: (_) {
                        if (_emailError != null) {
                          setState(() => _emailError = null);
                        }
                      },
                    ),
                    if (_emailError != null) _errorText(_emailError!),
                    const SizedBox(height: 12),

                    // Kata sandi
                    _label('Kata sandi'),
                    const SizedBox(height: 6),
                    _field(
                      _passC,
                      'Masukkan kata sandi',
                      obscure: _hidePass,
                      error: _passError != null,
                      onChanged: (_) {
                        if (_passError != null) {
                          setState(() => _passError = null);
                        }
                      },
                      suffix: _eye(
                        hide: _hidePass,
                        onTap: () => setState(() => _hidePass = !_hidePass),
                      ),
                    ),
                    if (_passError != null) _errorText(_passError!),
                    const SizedBox(height: 12),

                    // Ulangi kata sandi
                    _label('Ulangi kata sandi'),
                    const SizedBox(height: 6),
                    _field(
                      _confirmC,
                      'Ulangi kata sandi',
                      obscure: _hideConfirm,
                      error: _confirmError != null,
                      onChanged: (_) {
                        if (_confirmError != null) {
                          setState(() => _confirmError = null);
                        }
                      },
                      suffix: _eye(
                        hide: _hideConfirm,
                        onTap: () =>
                            setState(() => _hideConfirm = !_hideConfirm),
                      ),
                    ),
                    if (_confirmError != null) _errorText(_confirmError!),
                    const SizedBox(height: 16),

                    _registerButton(),
                    const SizedBox(height: 10),
                    const Center(
                      child: Text('atau',
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ),
                    const SizedBox(height: 10),
                    _googleButton(),
                  ],
                ),
              ),
            ),

            // Tombol kembali
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.maybePop(context),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.chevron_left, size: 22),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabs() => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F3F5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: (_loading || _googleLoading)
                    ? null
                    : () => Navigator.pushReplacement(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (_, __, ___) => const LoginScreen(),
                            transitionsBuilder: (_, anim, __, child) =>
                                FadeTransition(opacity: anim, child: child),
                            transitionDuration:
                                const Duration(milliseconds: 250),
                          ),
                        ),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                  child:
                      const Text('Masuk', style: TextStyle(color: Colors.grey)),
                ),
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [
                    BoxShadow(color: Color(0x14000000), blurRadius: 4),
                  ],
                ),
                child: const Text('Daftar',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      );

  Widget _label(String t) =>
      Text(t, style: const TextStyle(fontSize: 13, color: Color(0xFF374151)));

  Widget _errorText(String msg) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error, size: 14, color: _red),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              msg,
              style: const TextStyle(fontSize: 11, color: _red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _eye({required bool hide, required VoidCallback onTap}) {
    return IconButton(
      icon: Icon(
        hide ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        size: 18,
        color: Colors.grey,
      ),
      onPressed: onTap,
    );
  }

  Widget _field(
    TextEditingController c,
    String hint, {
    bool obscure = false,
    bool error = false,
    Widget? suffix,
    TextInputType? keyboard,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: c,
      obscureText: obscure,
      keyboardType: keyboard,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        suffixIcon: suffix,
        isDense: true,
        filled: error,
        fillColor: error ? const Color(0xFFFEF2F2) : null,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: error ? _red : const Color(0xFFE5E7EB),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: error ? _red : _green,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _registerButton() {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [_greenLight, _green]),
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
              color: Color(0x4022C55E), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: (_loading || _googleLoading) ? null : _register,
          child: Center(
            child: _loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.white),
                  )
                : const Text(
                    'Daftar',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _googleButton() {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFE5E7EB)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: (_loading || _googleLoading) ? null : _loginWithGoogle,
        child: _googleLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/logo google.webp',
                    width: 20,
                    height: 20,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.g_mobiledata, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Flexible(
                    child: Text(
                      'Lanjutkan dengan Google',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}