import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import 'pilih_avatar_sheet.dart';
import 'ubah_foto_sheet.dart';

/// Hasil dari layar Edit profil.
class HasilEditProfil {
  final String nama;
  final String? avatar; // path asset avatar
  final String? foto; // path file foto dari kamera / galeri

  const HasilEditProfil({required this.nama, this.avatar, this.foto});
}

class EditProfilScreen extends StatefulWidget {
  final String namaAwal;
  final String email;
  final String? avatarAwal;
  final String? fotoAwal;

  /// Dipanggil saat avatar baru dipilih, untuk menyimpannya
  /// (misalnya ke Provider / SharedPreferences).
  final Future<void> Function(String avatar)? onSimpanAvatar;

  /// Dipanggil saat foto dari kamera / galeri dipilih, untuk menyimpan
  /// path filenya.
  final Future<void> Function(String path)? onSimpanFoto;

  /// Dipanggil saat tombol "Simpan perubahan" ditekan.
  final Future<void> Function(HasilEditProfil hasil)? onSimpanProfil;

  const EditProfilScreen({
    super.key,
    required this.namaAwal,
    required this.email,
    this.avatarAwal,
    this.fotoAwal,
    this.onSimpanAvatar,
    this.onSimpanFoto,
    this.onSimpanProfil,
  });

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  static const Color _navy = Color(0xFF231A4A);
  static const Color _abuTeks = Color(0xFF7A7595);
  static const Color _ungu = Color(0xFF4A2BB8);
  static const Color _garis = Color(0xFFD9D4E8);
  static const Color _krem = Color(0xFFFFF3D6);
  static const Color _oranye = Color(0xFFE8731A);
  static const Color _hijau = Color(0xFF3CC47C);
  static const int _maksNama = 20;

  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _namaCtrl;
  String? _avatar; // avatar yang sedang tampil
  String? _avatarTersimpan; // avatar yang sudah tersimpan
  String? _fotoPath; // foto kamera / galeri yang sedang tampil
  String? _fotoTersimpan; // foto yang sudah tersimpan
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(text: widget.namaAwal);
    _avatar = widget.avatarAwal;
    _avatarTersimpan = widget.avatarAwal;
    _fotoPath = widget.fotoAwal;
    _fotoTersimpan = widget.fotoAwal;
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    super.dispose();
  }

  bool get _fotoBelumTersimpan =>
      _avatar != _avatarTersimpan || _fotoPath != _fotoTersimpan;
  bool get _bisaSimpan => _namaCtrl.text.trim().isNotEmpty && !_menyimpan;

  // Lembar "Ubah foto profil": Foto langsung, Galeri, atau Avatar
  Future<void> _ubahFoto() async {
    final pilihan = await tampilkanUbahFoto(context);
    if (pilihan == null || !mounted) return;

    switch (pilihan) {
      case FotoPilihan.kamera:
        await _ambilFoto(ImageSource.camera);
        break;
      case FotoPilihan.galeri:
        await _ambilFoto(ImageSource.gallery);
        break;
      case FotoPilihan.avatar:
        await _pilihAvatar();
        break;
    }
  }

  // Ambil foto dari kamera atau galeri
  Future<void> _ambilFoto(ImageSource sumber) async {
    try {
      final file = await _picker.pickImage(
        source: sumber,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (file == null || !mounted) return; // dibatalkan

      // Tampilkan foto baru + label "belum disimpan" selama proses simpan
      setState(() => _fotoPath = file.path);

      await widget.onSimpanFoto?.call(file.path);
      if (!mounted) return;
      setState(() => _fotoTersimpan = file.path);
      _tampilSnackbar('Foto profil diperbarui');
    } catch (_) {
      if (!mounted) return;
      _tampilSnackbar('Gagal mengambil foto', sukses: false);
    }
  }

  // Pilih avatar dari gambar yang tersedia
  Future<void> _pilihAvatar() async {
    final hasil = await tampilkanPilihAvatar(context, terpilih: _avatar);
    if (hasil == null || !mounted) return;
    if (hasil == _avatar && _fotoPath == null) return;

    // Tampilkan avatar baru (foto kamera / galeri diganti avatar)
    setState(() {
      _avatar = hasil;
      _fotoPath = null;
    });

    try {
      await widget.onSimpanAvatar?.call(hasil);
      if (!mounted) return;
      setState(() {
        _avatarTersimpan = hasil;
        _fotoTersimpan = null;
      });
      _tampilSnackbar('Foto profil diperbarui');
    } catch (_) {
      if (!mounted) return;
      _tampilSnackbar('Gagal menyimpan foto', sukses: false);
    }
  }

  void _tampilSnackbar(String pesan, {bool sukses = true}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: _navy,
          elevation: 0,
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: sukses ? _hijau : _oranye,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  sukses ? Icons.check_rounded : Icons.close_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  pesan,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  Future<void> _simpan() async {
    final hasil = HasilEditProfil(
      nama: _namaCtrl.text.trim(),
      avatar: _avatar,
      foto: _fotoPath,
    );

    setState(() => _menyimpan = true);
    try {
      await widget.onSimpanProfil?.call(hasil);
      if (!mounted) return;
      // Snackbar milik ScaffoldMessenger induk, jadi tetap tampil
      // di layar sebelumnya setelah layar ini ditutup.
      _tampilSnackbar('Perubahan profil disimpan');
      Navigator.pop(context, hasil);
    } catch (_) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      _tampilSnackbar('Gagal menyimpan perubahan', sukses: false);
    }
  }

  Color _warnaAvatar() {
    for (final a in daftarAvatar) {
      if (a.asset == _avatar) return a.warna;
    }
    return const Color(0xFFE6E1F5);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _krem,
      // Snackbar floating otomatis muncul tepat di atas bar tombol ini
      bottomNavigationBar: _barTombol(),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              const SizedBox(height: 24),
              _labelBagian('FOTO PROFIL'),
              const SizedBox(height: 8),
              _kartuFoto(),
              const SizedBox(height: 20),
              _labelBagian('DATA PENGGUNA'),
              const SizedBox(height: 8),
              _kartuData(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _garis),
            ),
            child: const Icon(Icons.chevron_left_rounded, color: _navy),
          ),
        ),
        const SizedBox(width: 14),
        const Text(
          'Edit profil',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: _navy,
          ),
        ),
      ],
    );
  }

  Widget _labelBagian(String teks) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        teks,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: _abuTeks,
        ),
      ),
    );
  }

  BoxDecoration _dekorKartu() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF1E7C8)),
      );

  // Isi lingkaran foto: foto kamera/galeri, avatar, atau ikon bawaan
  Widget _isiFoto() {
    if (_fotoPath != null) {
      return ClipOval(
        child: Image.file(
          File(_fotoPath!),
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.person_rounded,
            size: 44,
            color: Colors.white,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: _avatar == null
          ? const Icon(Icons.person_rounded, size: 44, color: Colors.white)
          : SvgPicture.asset(
              _avatar!,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.pets_rounded,
                size: 36,
                color: Colors.white,
              ),
            ),
    );
  }

  Widget _kartuFoto() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: _dekorKartu(),
      child: Column(
        children: [
          GestureDetector(
            onTap: _ubahFoto,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: _warnaAvatar(),
                shape: BoxShape.circle,
              ),
              child: _isiFoto(),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _ubahFoto,
            child: const Text(
              'Ubah foto',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: _ungu,
              ),
            ),
          ),
          if (_fotoBelumTersimpan) ...[
            const SizedBox(height: 6),
            const Text(
              'Foto baru belum disimpan',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: _oranye,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _kartuData() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _dekorKartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nama panggilan anak',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: _navy,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _namaCtrl,
            maxLength: _maksNama,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _navy,
            ),
            buildCounter: (_,
                    {required currentLength,
                    required isFocused,
                    maxLength}) =>
                null,
            decoration: InputDecoration(
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              suffixIcon: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    '${_namaCtrl.text.length}/$_maksNama',
                    style: const TextStyle(fontSize: 10, color: _abuTeks),
                  ),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _garis, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _ungu, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Nama ini tampil pada sapaan di Beranda.',
            style: TextStyle(fontSize: 10, color: _abuTeks),
          ),
          const SizedBox(height: 18),
          const Text(
            'Email orang tua',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: _navy,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFEDEAF8),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _garis, width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.email,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: _abuTeks,
                    ),
                  ),
                ),
                const Icon(Icons.lock_outline_rounded,
                    size: 18, color: _abuTeks),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Email tidak dapat diubah.',
            style: TextStyle(fontSize: 10, color: _abuTeks),
          ),
        ],
      ),
    );
  }

  Widget _barTombol() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14231A4A),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed:
                        _menyimpan ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _navy,
                      side: const BorderSide(color: _garis, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Batal',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _bisaSimpan ? _simpan : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _ungu,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFB9AEE0),
                      disabledForegroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _menyimpan
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Simpan perubahan',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w800),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}