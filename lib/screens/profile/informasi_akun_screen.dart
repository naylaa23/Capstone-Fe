import 'package:flutter/material.dart';

class InformasiAkunScreen extends StatelessWidget {
  const InformasiAkunScreen({super.key});

  static const Color _bg = Color(0xFFFFF3D6);
  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _label = Color(0xFF6B6490);
  static const Color _green = Color(0xFF1E9E5A);
  static const Color _divider = Color(0xFFEDE9F5);

  // ganti dengan data dari provider/API
  final String _namaPanggilan = 'Aisyah';
  final String _emailOrangTua = 'ibu.aisyah@gmail.com';
  final bool _emailTerverifikasi = true;
  final String _masukDengan = 'Email dan kata sandi';
  final String _bergabungSejak = '10 November 2026';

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
                  const Text(
                    'Informasi akun',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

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
                      _emailTerverifikasi ? 'Terverifikasi' : 'Belum verifikasi',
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