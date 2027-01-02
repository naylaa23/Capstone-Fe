import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_session.dart';
import '../../services/musik_service.dart';
import '../auth/login_screen.dart';
import 'dialog_keluar.dart';
import 'edit_profil_screen.dart';
import 'ganti_kata_sandi_screen.dart';
import 'informasi_akun_screen.dart';
import 'lencana_screen.dart';
import 'pilih_avatar_sheet.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => ProfilScreenState();
}

class ProfilScreenState extends State<ProfilScreen> {
  static const Color _bg = Color(0xFFFFF3D6);
  static const Color _header = Color(0xFFA98BF2);
  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _purpleDark = Color(0xFF4A2BB8);
  static const Color _chipBg = Color(0xFFE6DDFB);
  static const Color _green = Color(0xFF3CCB7F);
  static const Color _red = Color(0xFFE5195A);
  static const Color _divider = Color(0xFFF1EBDD);

  // Otomatis mengikuti item pertama di daftarAvatar agar path selalu cocok
  String get _avatarDefault =>
      daftarAvatar.isNotEmpty ? daftarAvatar.first.asset : '';

  bool _musikAktif = true;
  bool _loading = true;

  String _nama = '';
  String _email = '';
  int _bintang = 0;
  int _halamanIqro = 0;
  int _levelKuis = 0;
  List _previewBadges = [];
  int _lencanaDidapat = 0;
  int _lencanaTotal = 6;

  String _avatarAsset = '';
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _avatarAsset = _avatarDefault;
    _initProfile();
  }

  /// Dipanggil otomatis oleh DashboardScreen setiap kali tab Profil dipilih.
  Future<void> refresh() async {
    await _fetchProfile();
  }

  String _avatarValid(String? path) {
    for (final a in daftarAvatar) {
      if (a.asset == path) return a.asset;
    }
    return _avatarDefault;
  }

  String _extractErrorMessage(String body, String fallback) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['message'] != null) {
        final msg = decoded['message'];
        if (msg is List && msg.isNotEmpty) return msg.join(', ');
        if (msg is String && msg.isNotEmpty) return msg;
      }
    } catch (_) {}
    return fallback;
  }

  Future<void> _initProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await MusikService.instance.muat();
    if (!mounted) return;

    setState(() {
      _nama = prefs.getString('user_name') ??
          (ApiSession.userName.isNotEmpty ? ApiSession.userName : 'Pengguna');
      _email = prefs.getString('user_email') ?? '';
      _avatarAsset = _avatarValid(prefs.getString('avatar_asset'));
      _avatarUrl = prefs.getString('avatar_url');
      _musikAktif = MusikService.instance.aktif.value;
    });

    await _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? ApiSession.accessToken;

      if (token.isEmpty) {
        if (mounted) setState(() => _loading = false);
        return;
      }

      final response = await http.get(
        Uri.parse('${ApiSession.baseUrl}/users/me'),
        headers: ApiSession.headers(token: token),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final Map data = jsonDecode(response.body) as Map;
        final Map stats = (data['stats'] as Map?) ?? {};
        final List rawBadges = (data['previewBadges'] as List?) ?? [];

        final String serverName = data['fullName']?.toString() ?? _nama;
        final String serverEmail = data['email']?.toString() ?? _email;
        final String serverAvatar = data['avatarUrl']?.toString().trim() ?? '';

        String nextAvatarAsset = _avatarDefault;
        String? nextAvatarUrl;

        if (serverAvatar.isNotEmpty) {
          if (serverAvatar.startsWith('assets/')) {
            nextAvatarAsset = _avatarValid(serverAvatar);
            await prefs.setString('avatar_asset', nextAvatarAsset);
            await prefs.remove('avatar_url');
          } else {
            final resolved = ApiSession.resolveAssetUrl(serverAvatar);
            if (resolved != null) {
              nextAvatarUrl = resolved;
              await prefs.setString('avatar_url', resolved);
            }
          }
        } else {
          await prefs.remove('avatar_url');
          if (_avatarDefault.isNotEmpty) {
            await prefs.setString('avatar_asset', _avatarDefault);
          }
        }

        final int didapatPreview =
            rawBadges.where((b) => b is Map && b['unlocked'] == true).length;

        await prefs.setString('user_name', serverName);
        await prefs.setString('user_email', serverEmail);
        ApiSession.userName = serverName;

        if (!mounted) return;
        setState(() {
          _nama = serverName;
          _email = serverEmail;
          _avatarAsset = nextAvatarAsset;
          _avatarUrl = nextAvatarUrl;
          _bintang = (stats['stars'] as num?)?.toInt() ?? 0;
          _halamanIqro = (stats['iqroPages'] as num?)?.toInt() ?? 0;
          _levelKuis = (stats['quizLevel'] as num?)?.toInt() ?? 0;
          _previewBadges = rawBadges.map((e) => Map.from(e as Map)).toList();
          _lencanaDidapat =
              (data['unlockedBadgeCount'] as num?)?.toInt() ?? didapatPreview;
          _lencanaTotal = (data['totalBadgeCount'] as num?)?.toInt() ?? 6;
          _loading = false;
        });
      } else {
        debugPrint(
          'ERROR _fetchProfile: ${response.statusCode} ${response.body}',
        );
        setState(() => _loading = false);
      }
    } catch (e) {
      debugPrint('ERROR _fetchProfile: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateProfileToServer(String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) {
      throw Exception('Nama tidak boleh kosong');
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token') ?? ApiSession.accessToken;
    if (token.isEmpty) {
      throw Exception('Sesi login habis, silakan masuk ulang');
    }

    final response = await http.patch(
      Uri.parse('${ApiSession.baseUrl}/users/me'),
      headers: ApiSession.headers(token: token),
      body: jsonEncode({'fullName': trimmed}),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final msg = _extractErrorMessage(
        response.body,
        'Gagal menyimpan nama (${response.statusCode})',
      );
      debugPrint(
        'ERROR _updateProfileToServer: ${response.statusCode} ${response.body}',
      );
      throw Exception(msg);
    }

    String savedName = trimmed;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map && decoded['fullName'] != null) {
        savedName = decoded['fullName'].toString();
      }
    } catch (_) {}

    await prefs.setString('user_name', savedName);
    ApiSession.userName = savedName;
    if (mounted) {
      setState(() => _nama = savedName);
    }
  }

  Future<void> _savePresetAvatarToServer(String avatar) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token') ?? ApiSession.accessToken;
    if (token.isEmpty) {
      throw Exception('Sesi login habis, silakan masuk ulang');
    }

    final response = await http.patch(
      Uri.parse('${ApiSession.baseUrl}/users/me'),
      headers: ApiSession.headers(token: token),
      body: jsonEncode({'avatarUrl': avatar}),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final msg = _extractErrorMessage(
        response.body,
        'Gagal menyimpan avatar (${response.statusCode})',
      );
      debugPrint(
        'ERROR _savePresetAvatarToServer: ${response.statusCode} ${response.body}',
      );
      throw Exception(msg);
    }

    final validAvatar = _avatarValid(avatar);
    await prefs.setString('avatar_asset', validAvatar);
    await prefs.remove('avatar_url');
    await prefs.remove('foto_path');

    if (mounted) {
      setState(() {
        _avatarAsset = validAvatar;
        _avatarUrl = null;
      });
    }
  }

  Future<void> _uploadAvatarBytesToServer(
    Uint8List bytes,
    String filename,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token') ?? ApiSession.accessToken;
    if (token.isEmpty) {
      throw Exception('Sesi login habis, silakan masuk ulang');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiSession.baseUrl}/users/me/avatar'),
    );
    request.headers.addAll(ApiSession.authHeaders(token: token));
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: filename.isNotEmpty ? filename : 'avatar.jpg',
      ),
    );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final fallback = response.statusCode == 413
          ? 'Ukuran foto terlalu besar (maks 2 MB)'
          : 'Gagal mengunggah foto (${response.statusCode})';
      final msg = _extractErrorMessage(response.body, fallback);
      debugPrint(
        'ERROR _uploadAvatarBytesToServer: ${response.statusCode} ${response.body}',
      );
      throw Exception(msg);
    }

    final decoded = jsonDecode(response.body);
    final serverAvatar = decoded is Map ? decoded['avatarUrl']?.toString() : null;
    final resolved = ApiSession.resolveAssetUrl(serverAvatar);
    if (resolved == null) {
      throw Exception('URL foto dari server tidak valid');
    }

    await prefs.setString('avatar_url', resolved);
    await prefs.remove('foto_path');

    if (mounted) {
      setState(() => _avatarUrl = resolved);
    }
  }

  Future<void> _uploadAvatarToServer(String filePath) async {
    final xfile = XFile(filePath);
    final bytes = await xfile.readAsBytes();
    final filename = xfile.name.isNotEmpty ? xfile.name : 'avatar.jpg';
    await _uploadAvatarBytesToServer(bytes, filename);
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('avatar_url');
    await prefs.remove('avatar_asset');
    await prefs.remove('foto_path');

    ApiSession.accessToken = '';
    ApiSession.userName = '';

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Color _warnaAvatar() {
    for (final a in daftarAvatar) {
      if (a.asset == _avatarAsset) return a.warna;
    }
    return const Color(0xFFE6E1F5);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _bg,
      child: RefreshIndicator(
        onRefresh: _fetchProfile,
        color: _purpleDark,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: 60),
              Text(
                _nama.isEmpty ? 'Memuat...' : _nama,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _email,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 12),
              _buildEditButton(),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStats(),
                    const SizedBox(height: 22),
                    _buildLencanaHeader(),
                    const SizedBox(height: 10),
                    _buildBadges(),
                    const SizedBox(height: 18),
                    _buildMenu(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: double.infinity,
          height: top + 120,
          padding: EdgeInsets.fromLTRB(20, top + 16, 20, 0),
          decoration: const BoxDecoration(
            color: _header,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          ),
          child: const Align(
            alignment: Alignment.topLeft,
            child: Text(
              'Profil',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -50,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: _warnaAvatar(),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: _isiAvatar(),
          ),
        ),
      ],
    );
  }

  Widget _avatarSvgFallback() {
    if (_avatarAsset.isEmpty) {
      return const Center(
        child: Icon(Icons.person_rounded, size: 46, color: Colors.white),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(14),
      child: SvgPicture.asset(
        _avatarAsset,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.pets_rounded,
          size: 40,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _isiAvatar() {
    if (_avatarUrl != null && _avatarUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          _avatarUrl!,
          width: 100,
          height: 100,
          fit: BoxFit.cover,
          errorBuilder: (ctx, err, _) {
            debugPrint('ERROR load avatarUrl ($_avatarUrl): $err');
            return _avatarSvgFallback();
          },
        ),
      );
    }
    return _avatarSvgFallback();
  }

  Widget _buildEditButton() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EditProfilScreen(
              namaAwal: _nama,
              email: _email,
              avatarAwal: _avatarAsset,
              avatarUrlAwal: _avatarUrl,
              onSimpanAvatar: _savePresetAvatarToServer,
              onSimpanFoto: _uploadAvatarToServer,
              onSimpanFotoBytes: _uploadAvatarBytesToServer,
              onSimpanProfil: (hasil) async {
                await _updateProfileToServer(hasil.nama);
              },
            ),
          ),
        ).then((_) => _fetchProfile());
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _purpleDark, width: 1.5),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit_outlined, size: 14, color: _purpleDark),
            SizedBox(width: 4),
            Text(
              'Edit profil',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _purpleDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStats() {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            value: _loading ? '-' : '$_bintang',
            label: 'Bintang',
            icon: const Icon(
              Icons.star_rounded,
              size: 20,
              color: Color(0xFF1F1B3A),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            value: _loading ? '-' : '$_halamanIqro',
            label: 'Halaman Iqro',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            value: _loading ? '-' : '$_levelKuis',
            label: 'Level Kuis',
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required String value,
    required String label,
    Widget? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[icon, const SizedBox(width: 4)],
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildLencanaHeader() {
    return Row(
      children: [
        const Text(
          'Lencana',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: _navy,
          ),
        ),
        if (!_loading) ...[
          const SizedBox(width: 14),
          Text(
            '$_lencanaDidapat/$_lencanaTotal',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF6C56B8),
            ),
          ),
        ],
        const Spacer(),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LencanaScreen()),
          ).then((_) => _fetchProfile()),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Lihat semua',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _purpleDark,
                ),
              ),
              SizedBox(width: 2),
              Icon(Icons.chevron_right_rounded, size: 22, color: _purpleDark),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBadges() {
    final List badgeItems = _previewBadges.isNotEmpty
        ? _previewBadges
        : [
            {
              'code': 'PEMBACA_PEMULA',
              'title': 'Lancar Membaca Iqro 1',
              'unlocked': false,
            },
            {
              'code': 'TULISAN_RAPI',
              'title': 'Tulisan Rapi',
              'unlocked': false,
            },
            {
              'code': 'AHLI_HURUF_AWAL',
              'title': 'Ahli Huruf Awal',
              'unlocked': false,
            },
          ];

    return Row(
      children: [
        for (int i = 0; i < badgeItems.length && i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: _buildDynamicBadgeCard(badgeItems[i] as Map)),
        ],
      ],
    );
  }

  _GayaLencana _gayaLencana(String code) {
    final String c = code.toUpperCase();

    if (c == 'PEMBACA_PEMULA' || (c.contains('IQRO') && c.contains('1'))) {
      return const _GayaLencana(
        Icons.menu_book_rounded,
        Color(0xFFFFE0C2),
        Color(0xFFFF9A4D),
      );
    }
    if (c.contains('IQRO') && c.contains('2')) {
      return const _GayaLencana(
        Icons.menu_book_rounded,
        Color(0xFFD3E9FF),
        Color(0xFF4C9BF0),
      );
    }
    if (c.contains('TULIS')) {
      return const _GayaLencana(
        Icons.edit_rounded,
        Color(0xFFCDF2DD),
        Color(0xFF4CD787),
      );
    }
    if (c.contains('BINTANG')) {
      return const _GayaLencana(
        Icons.star_rounded,
        Color(0xFFFFE9A8),
        Color(0xFFFFC21F),
      );
    }
    if (c.contains('AWAL')) {
      return const _GayaLencana(
        Icons.spellcheck_rounded,
        Color(0xFFE3D7FF),
        Color(0xFF8B5CF6),
      );
    }
    if (c.contains('TENGAH')) {
      return const _GayaLencana(
        Icons.translate_rounded,
        Color(0xFFBAE6FD),
        Color(0xFF0EA5E9),
      );
    }
    if (c.contains('AKHIR')) {
      return const _GayaLencana(
        Icons.flag_rounded,
        Color(0xFFFFD6E6),
        Color(0xFFF86FA8),
      );
    }
    if (c.contains('MENYAMBUNG')) {
      return const _GayaLencana(
        Icons.link_rounded,
        Color(0xFFFED7AA),
        Color(0xFFF97316),
      );
    }

    return const _GayaLencana(
      Icons.verified_rounded,
      Color(0xFFCDF2DD),
      Color(0xFF3CC47C),
    );
  }

  String _judulDesain(String code, String cadangan) {
    final String c = code.toUpperCase();

    if (c == 'PEMBACA_PEMULA' || (c.contains('IQRO') && c.contains('1'))) {
      return 'Lancar Membaca Iqro 1';
    }
    if (c.contains('IQRO') && c.contains('2')) return 'Lancar Membaca Iqro 2';
    if (c.contains('TULIS')) return 'Tulisan Rapi';
    if (c.contains('AWAL')) return 'Ahli Huruf Awal';
    if (c.contains('TENGAH')) return 'Ahli Huruf Tengah';
    if (c.contains('AKHIR')) return 'Ahli Huruf Akhir';
    if (c.contains('MENYAMBUNG')) return 'Ahli Menyambung';
    return cadangan;
  }

  Widget _buildDynamicBadgeCard(Map badge) {
    final bool unlocked = badge['unlocked'] == true;
    final String code = badge['code']?.toString() ?? '';
    final String title =
        _judulDesain(code, badge['title']?.toString() ?? 'Lencana');

    if (!unlocked) {
      return _badgeCard(
        icon: Icons.lock_outline_rounded,
        bg: const Color(0xFFEFEBFA),
        iconBg: const Color(0xFFD6D0EC),
        iconColor: const Color(0xFF6B5FA8),
        label: title,
        terkunci: true,
      );
    }

    final gaya = _gayaLencana(code);
    return _badgeCard(
      icon: gaya.ikon,
      bg: gaya.bg,
      iconBg: gaya.iconBg,
      iconColor: Colors.white,
      label: title,
    );
  }

  Widget _badgeCard({
    required IconData icon,
    required Color bg,
    required Color iconBg,
    required Color iconColor,
    required String label,
    bool terkunci = false,
  }) {
    return Container(
      height: 92,
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: terkunci ? const Color(0xFF6B5FA8) : _navy,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenu() {
    final menuWidgets = [
      _menuItem(
        icon: Icons.person_outline_rounded,
        label: 'Informasi akun',
        trailing: const Icon(Icons.chevron_right_rounded, color: _navy),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const InformasiAkunScreen()),
        ),
      ),
      _menuItem(
        icon: Icons.lock_outline_rounded,
        label: 'Ganti kata sandi',
        trailing: const Icon(Icons.chevron_right_rounded, color: _navy),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const GantiKataSandiScreen()),
        ),
      ),
      _menuItem(
        icon: Icons.music_note_outlined,
        label: 'Musik',
        trailing: Switch(
          value: _musikAktif,
          activeThumbColor: Colors.white,
          activeTrackColor: _green,
          onChanged: (v) async {
            setState(() => _musikAktif = v);
            await MusikService.instance.aturAktif(v);
          },
        ),
      ),
      _menuItem(
        icon: Icons.logout_rounded,
        label: 'Keluar',
        warna: _red,
        iconBg: const Color(0xFFFFE3EC),
        onTap: () async {
          final keluar = await tampilkanDialogKeluar(context);
          if (keluar == true) {
            await _logout();
          }
        },
      ),
    ];

    final isi = [
      for (int i = 0; i < menuWidgets.length; i++) ...[
        if (i > 0)
          const Divider(
            height: 1,
            thickness: 1,
            indent: 14,
            endIndent: 14,
            color: _divider,
          ),
        menuWidgets[i],
      ],
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(children: isi),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String label,
    Widget? trailing,
    VoidCallback? onTap,
    Color warna = _navy,
    Color iconBg = _chipBg,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 20,
                color: warna == _navy ? _purpleDark : warna,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: warna,
                ),
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }
}

class _GayaLencana {
  final IconData ikon;
  final Color bg;
  final Color iconBg;

  const _GayaLencana(this.ikon, this.bg, this.iconBg);
}