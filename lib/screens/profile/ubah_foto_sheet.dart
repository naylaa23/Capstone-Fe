import 'package:flutter/material.dart';

/// Pilihan anak di lembar "Ubah foto profil".
enum FotoPilihan { kamera, galeri, avatar }

/// Menampilkan lembar "Ubah foto profil" dari bawah layar.
/// Mengembalikan pilihan anak, atau null kalau dibatalkan / ditutup.
Future<FotoPilihan?> tampilkanUbahFoto(BuildContext context) {
  return showModalBottomSheet<FotoPilihan>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x8C231A4A),
    builder: (_) => const _LembarUbahFoto(),
  );
}

class _LembarUbahFoto extends StatelessWidget {
  const _LembarUbahFoto();

  static const Color _navy = Color(0xFF231A4A);
  static const Color _abuTeks = Color(0xFF7A7595);
  static const Color _oranye = Color(0xFFFF9A4D);
  static const Color _biru = Color(0xFF3B9BF0);
  static const Color _pink = Color(0xFFF86FA8);
  static const Color _garis = Color(0xFFD9D4E8);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gagang kecil di atas
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _garis,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              const Text(
                'Ubah foto profil',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 22),

              // Tiga pilihan
              Row(
                children: [
                  _pilihan(
                    context,
                    warna: _oranye,
                    ikon: Icons.photo_camera_rounded,
                    judul: 'Foto langsung',
                    keterangan: 'Pakai kamera',
                    nilai: FotoPilihan.kamera,
                  ),
                  _pilihan(
                    context,
                    warna: _biru,
                    ikon: Icons.image_rounded,
                    judul: 'Galeri',
                    keterangan: 'Dari foto di HP',
                    nilai: FotoPilihan.galeri,
                  ),
                  _pilihan(
                    context,
                    warna: _pink,
                    ikon: Icons.person_rounded,
                    judul: 'Avatar',
                    keterangan: 'Gambar tersedia',
                    nilai: FotoPilihan.avatar,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Tombol batal
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _navy,
                    side: const BorderSide(color: _garis, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Batal',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Satu pilihan: lingkaran berwarna + judul + keterangan
  Widget _pilihan(
    BuildContext context, {
    required Color warna,
    required IconData ikon,
    required String judul,
    required String keterangan,
    required FotoPilihan nilai,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pop(context, nilai),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
                child: Icon(ikon, size: 30, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text(
                judul,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                keterangan,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: _abuTeks,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}