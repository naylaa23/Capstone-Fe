import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'informasi_akun_screen.dart';
import 'edit_profil_screen.dart';
import 'ganti_kata_sandi_screen.dart';
import 'dialog_keluar.dart';
import 'pilih_avatar_sheet.dart';
import 'lencana_screen.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  static const Color _bg = Color(0xFFFFF3D6);
  static const Color _header = Color(0xFFA98BF2);
  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _purpleDark = Color(0xFF4A2BB8);
  static const Color _chipBg = Color(0xFFE6DDFB);
  static const Color _green = Color(0xFF3CCB7F);
  static const Color _red = Color(0xFFE5195A);
  static const Color _divider = Color(0xFFF1EBDD);

  bool _suaraAktif = true;

  //ganti dengan data dari provider/API
  String _nama = 'Aisyah';
  final String _email = 'ibu.aisyah@gmail.com';
  final int _bintang = 12;
  final int _halamanIqro = 5;
  final int _levelKuis = 3;

  // Avatar profil (path asset). Warna latarnya diambil otomatis dari
  // daftarAvatar di pilih_avatar_sheet.dart.
  String _avatarAsset = 'assets/images/avatars/burung_hantu.svg';

  // Foto dari kamera / galeri (path file). Kalau tidak null, foto ini yang
  // tampil, bukan avatar.
  String? _fotoPath;

  /// Warna latar avatar yang sedang dipakai, sama dengan di layar Edit profil.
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
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context),
            const SizedBox(height: 60),
            Text(
              _nama,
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
                  const SizedBox(height: 20),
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
    );
  }

  // Header ungu + avatar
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
              color: _warnaAvatar(), // ikut berubah sesuai avatar yang dipilih
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: _isiAvatar(),
          ),
        ),
      ],
    );
  }

  // Isi lingkaran: foto kamera/galeri kalau ada, kalau tidak avatar SVG
  Widget _isiAvatar() {
    if (_fotoPath != null) {
      return ClipOval(
        child: Image.file(
          File(_fotoPath!),
          width: 100,
          height: 100,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.person_rounded,
            size: 48,
            color: Colors.white,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(14),
      child: SvgPicture.asset(
        _avatarAsset,
        fit: BoxFit.contain,
      ),
    );
  }

  // Tombol Edit profil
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
              fotoAwal: _fotoPath,

              // Dipanggil saat avatar baru dipilih di layar edit.
              // Avatar menggantikan foto kamera / galeri.
              onSimpanAvatar: (avatar) async {
                if (!mounted) return;
                setState(() {
                  _avatarAsset = avatar;
                  _fotoPath = null;
                });
              },

              // Dipanggil saat foto dari kamera / galeri dipilih.
              onSimpanFoto: (path) async {
                if (!mounted) return;
                setState(() => _fotoPath = path);
              },

              // Dipanggil saat "Simpan perubahan" ditekan.
              onSimpanProfil: (hasil) async {
                if (!mounted) return;
                setState(() {
                  _nama = hasil.nama;
                  if (hasil.avatar != null) _avatarAsset = hasil.avatar!;
                  _fotoPath = hasil.foto; // null = pakai avatar
                });
              },
            ),
          ),
        );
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

  // Statistik
  Widget _buildStats() {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            value: '$_bintang',
            label: 'Bintang',
            icon: const Icon(Icons.star_rounded,
                size: 20, color: Color(0xFF1F1B3A)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
            child: _statCard(value: '$_halamanIqro', label: 'Halaman Iqro')),
        const SizedBox(width: 10),
        Expanded(child: _statCard(value: '$_levelKuis', label: 'Level Kuis')),
      ],
    );
  }

  Widget _statCard(
      {required String value, required String label, Widget? icon}) {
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

  // ---------- Lencana ----------
  Widget _buildLencanaHeader() {
    return Row(
      children: [
        const Text(
          'Lencana',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: _navy,
          ),
        ),
        const Spacer(),
        GestureDetector(
          // buka halaman semua lencana
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LencanaScreen()),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Lihat semua',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _purpleDark,
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 16, color: _purpleDark),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBadges() {
    return Row(
      children: [
        Expanded(
          child: _badgeCard(
            icon: Icons.menu_book_rounded,
            bg: const Color(0xFFD3F5E1),
            iconBg: _green,
            iconColor: Colors.white,
            label: 'Pembaca Pemula',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _badgeCard(
            icon: Icons.edit_rounded,
            bg: const Color(0xFFFFDDEA),
            iconBg: const Color(0xFFF0558B),
            iconColor: Colors.white,
            label: 'Tulisan Rapi',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _badgeCard(
            icon: Icons.lock_rounded,
            bg: const Color(0xFFEAE4F8),
            iconBg: const Color(0xFFD6CDEE),
            iconColor: const Color(0xFF8F86A8),
            label: 'Juara Kuis',
            terkunci: true,
          ),
        ),
      ],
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
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: terkunci ? const Color(0xFF6E668C) : _navy,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Menu ----------
  Widget _buildMenu() {
    final items = <Widget>[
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
        icon: Icons.volume_up_outlined,
        label: 'Suara dan bunyi huruf',
        trailing: Switch(
          value: _suaraAktif,
          activeThumbColor: Colors.white,
          activeTrackColor: _green,
          onChanged: (v) => setState(() => _suaraAktif = v),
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
            // proses logout
          }
        },
      ),
    ];

    // Garis tipis di antara item menu
    final isi = <Widget>[];
    for (int i = 0; i < items.length; i++) {
      if (i > 0) {
        isi.add(const Divider(
          height: 1,
          thickness: 1,
          indent: 14,
          endIndent: 14,
          color: _divider,
        ));
      }
      isi.add(items[i]);
    }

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
              child: Icon(icon,
                  size: 20, color: warna == _navy ? _purpleDark : warna),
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