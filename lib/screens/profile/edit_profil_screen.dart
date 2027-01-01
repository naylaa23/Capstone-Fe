import 'dart:io';

import 'package:flutter/foundation.dart';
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
  final Uint8List? fotoBytes; // isi byte foto (aman untuk Android & Web)
  final String? fotoName; // nama file foto asli

  const HasilEditProfil({
    required this.nama,
    this.avatar,
    this.foto,
    this.fotoBytes,
    this.fotoName,
  });
}

class EditProfilScreen extends StatefulWidget {
  final String namaAwal;
  final String email;
  final String? avatarAwal;
  final String? avatarUrlAwal; // URL foto profil dari server / Google
  final String? fotoAwal;

  /// Dipanggil saat avatar baru dipilih, untuk menyimpannya ke server / lokal.
  final Future<void> Function(String avatar)? onSimpanAvatar;

  /// Dipanggil saat foto dari kamera / galeri dipilih (legacy path).
  final Future<void> Function(String path)? onSimpanFoto;

  /// Dipanggil saat foto dari kamera / galeri dipilih dalam bentuk bytes
  /// (aman untuk Android & Web, tanpa membaca file dua kali).
  final Future<void> Function(Uint8List bytes, String filename)?
      onSimpanFotoBytes;

  /// Dipanggil saat tombol "Simpan perubahan" ditekan.
  final Future<void> Function(HasilEditProfil hasil)? onSimpanProfil;

  const EditProfilScreen({
    super.key,
    required this.namaAwal,
    required this.email,
    this.avatarAwal,
    this.avatarUrlAwal,
    this.fotoAwal,
    this.onSimpanAvatar,
    this.onSimpanFoto,
    this.onSimpanFotoBytes,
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
  static const int _maksUkuranFotoBytes = 2 * 1024 * 1024; // 2 MB

  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _namaCtrl;
  String? _avatar; // avatar yang sedang tampil
  String? _avatarTersimpan; // avatar yang sudah tersimpan
  String? _avatarUrl; // URL foto dari server / Google
  String? _avatarUrlTersimpan;
  String? _fotoPath; // foto kamera / galeri yang sedang tampil
  String? _fotoTersimpan; // foto yang sudah tersimpan
  Uint8List? _fotoBytes; // byte foto baru untuk preview & upload lintas platform
  String? _fotoName;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(text: widget.namaAwal);
    _avatar = widget.avatarAwal;
    _avatarTersimpan = widget.avatarAwal;
    _avatarUrl = widget.avatarUrlAwal;
    _avatarUrlTersimpan = widget.avatarUrlAwal;
    _fotoPath = widget.fotoAwal;
    _fotoTersimpan = widget.fotoAwal;
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    super.dispose();
  }

  bool get _fotoBelumTersimpan =>
      _avatar != _avatarTersimpan ||
      _fotoPath != _fotoTersimpan ||
      _avatarUrl != _avatarUrlTersimpan;
  bool get _bisaSimpan => _namaCtrl.text.trim().isNotEmpty && !_menyimpan;

  String _formatError(Object e, String fallback) {
    final raw = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '').trim();
    if (raw.isEmpty) return fallback;
    return raw.length > 100 ? '${raw.substring(0, 100)}...' : raw;
  }

  // Pastikan nama file selalu berakhiran ekstensi yang sesuai magic bytes asli
  String _buildSafeFilename(Uint8List bytes, String originalName) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'avatar.jpg';
    }
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'avatar.png';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'avatar.webp';
    }

    final lower = originalName.toLowerCase();
    if (lower.endsWith('.png')) return 'avatar.png';
    if (lower.endsWith('.webp')) return 'avatar.webp';
    return 'avatar.jpg';
  }

  // Lembar "Ubah foto profil": Foto langsung, Galeri, atau Avatar
  Future<void> _ubahFoto() async {
    if (_menyimpan) return;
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

  // Ambil & kompres foto dari kamera atau galeri (maks 512x512, kualitas 75)
  Future<void> _ambilFoto(ImageSource sumber) async {
    XFile? picked;
    Uint8List? pickedBytes;
    try {
      picked = await _picker.pickImage(
        source: sumber,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );
      if (picked == null || !mounted) return; // dibatalkan
      pickedBytes = await picked.readAsBytes();
    } catch (e) {
      debugPrint('ERROR _ambilFoto (pick): $e');
      if (!mounted) return;
      _tampilSnackbar(_formatError(e, 'Gagal mengambil foto'), sukses: false);
      return;
    }

    if (!mounted) return;

    if (pickedBytes.length > _maksUkuranFotoBytes) {
      _tampilSnackbar(
        'Ukuran foto melebihi 2 MB. Pilih gambar yang lebih kecil.',
        sukses: false,
      );
      return;
    }

    final pickedPath = picked.path;
    final safeName = _buildSafeFilename(pickedBytes, picked.name);
    debugPrint(
      'PICKED_PHOTO bytes=${pickedBytes.length} name=$safeName raw=${picked.name}',
    );

    final prevFotoPath = _fotoPath;
    final prevFotoBytes = _fotoBytes;
    final prevFotoName = _fotoName;
    final prevAvatarUrl = _avatarUrl;

    // Tampilkan preview foto baru + kunci tombol selama upload
    setState(() {
      _fotoPath = pickedPath;
      _fotoBytes = pickedBytes;
      _fotoName = safeName;
      _avatarUrl = null;
      _menyimpan = true;
    });

    try {
      if (widget.onSimpanFotoBytes != null) {
        await widget.onSimpanFotoBytes!(pickedBytes, safeName);
      } else if (widget.onSimpanFoto != null) {
        await widget.onSimpanFoto!(pickedPath);
      }
      if (!mounted) return;
      setState(() {
        _fotoTersimpan = pickedPath;
        _avatarUrlTersimpan = null;
      });
      _tampilSnackbar('Foto profil diperbarui');
    } catch (e) {
      debugPrint('ERROR _ambilFoto (save): $e');
      if (!mounted) return;
      setState(() {
        _fotoPath = prevFotoPath;
        _fotoBytes = prevFotoBytes;
        _fotoName = prevFotoName;
        _avatarUrl = prevAvatarUrl;
      });
      _tampilSnackbar(_formatError(e, 'Gagal menyimpan foto'), sukses: false);
    } finally {
      if (mounted) {
        setState(() => _menyimpan = false);
      }
    }
  }

  // Pilih avatar dari gambar yang tersedia
  Future<void> _pilihAvatar() async {
    final hasil = await tampilkanPilihAvatar(context, terpilih: _avatar);
    if (hasil == null || !mounted) return;
    if (hasil == _avatar &&
        _fotoPath == null &&
        _fotoBytes == null &&
        _avatarUrl == null) {
      return;
    }

    final prevAvatar = _avatar;
    final prevFotoPath = _fotoPath;
    final prevFotoBytes = _fotoBytes;
    final prevFotoName = _fotoName;
    final prevAvatarUrl = _avatarUrl;

    // Tampilkan avatar baru (foto kamera / galeri / URL diganti avatar)
    setState(() {
      _avatar = hasil;
      _fotoPath = null;
      _fotoBytes = null;
      _fotoName = null;
      _avatarUrl = null;
      _menyimpan = true;
    });

    try {
      await widget.onSimpanAvatar?.call(hasil);
      if (!mounted) return;
      setState(() {
        _avatarTersimpan = hasil;
        _fotoTersimpan = null;
        _avatarUrlTersimpan = null;
      });
      _tampilSnackbar('Foto profil diperbarui');
    } catch (e) {
      debugPrint('ERROR _pilihAvatar: $e');
      if (!mounted) return;
      setState(() {
        _avatar = prevAvatar;
        _fotoPath = prevFotoPath;
        _fotoBytes = prevFotoBytes;
        _fotoName = prevFotoName;
        _avatarUrl = prevAvatarUrl;
      });
      _tampilSnackbar(_formatError(e, 'Gagal menyimpan foto'), sukses: false);
    } finally {
      if (mounted) {
        setState(() => _menyimpan = false);
      }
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
      fotoBytes: _fotoBytes,
      fotoName: _fotoName,
    );

    setState(() => _menyimpan = true);
    try {
      await widget.onSimpanProfil?.call(hasil);
      if (!mounted) return;
      _tampilSnackbar('Perubahan profil disimpan');
      Navigator.pop(context, hasil);
    } catch (e) {
      debugPrint('ERROR _simpan: $e');
      if (!mounted) return;
      setState(() => _menyimpan = false);
      _tampilSnackbar(
        _formatError(e, 'Gagal menyimpan perubahan'),
        sukses: false,
      );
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

  Widget _avatarFallback() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: (_avatar == null || _avatar!.isEmpty)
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

  // Isi lingkaran foto: byte baru, file lokal (non-Web), URL server, avatar, atau ikon bawaan
  Widget _isiFoto() {
    if (_fotoBytes != null) {
      return ClipOval(
        child: Image.memory(
          _fotoBytes!,
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _avatarFallback(),
        ),
      );
    }

    if (!kIsWeb && _fotoPath != null) {
      return ClipOval(
        child: Image.file(
          File(_fotoPath!),
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _avatarFallback(),
        ),
      );
    }

    if (_avatarUrl != null && _avatarUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          _avatarUrl!,
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _avatarFallback(),
        ),
      );
    }

    return _avatarFallback();
  }

  Widget _kartuFoto() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: _dekorKartu(),
      child: Column(
        children: [
          GestureDetector(
            onTap: _menyimpan ? null : _ubahFoto,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: _warnaAvatar(),
                    shape: BoxShape.circle,
                  ),
                  child: _isiFoto(),
                ),
                if (_menyimpan)
                  Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      color: Color(0x66231A4A),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _menyimpan ? null : _ubahFoto,
            child: Text(
              _menyimpan ? 'Menyimpan...' : 'Ubah foto',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: _ungu,
              ),
            ),
          ),
          if (_fotoBelumTersimpan && !_menyimpan) ...[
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