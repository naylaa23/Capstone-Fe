import 'package:flutter/material.dart';

/// Halaman Ganti kata sandi.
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
  bool _sudahCoba = false; // true setelah tombol simpan ditekan

  @override
  void initState() {
    super.initState();
    for (final c in [_lamaCtrl, _baruCtrl, _ulangCtrl]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _lamaCtrl.dispose();
    _baruCtrl.dispose();
    _ulangCtrl.dispose();
    super.dispose();
  }

  // ---- Validasi ----
  String? get _errLama =>
      _sudahCoba && _lamaCtrl.text.isEmpty ? 'Isi kata sandi lama dulu ya.' : null;

  String? get _errBaru =>
      _sudahCoba && _baruCtrl.text.length < _minPanjang
          ? 'Kata sandi minimal $_minPanjang karakter.'
          : null;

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

  void _simpan() {
    setState(() => _sudahCoba = true);

    final valid = _lamaCtrl.text.isNotEmpty &&
        _baruCtrl.text.length >= _minPanjang &&
        _ulangCtrl.text == _baruCtrl.text;
    if (!valid) return;

    // TODO: panggil API ganti kata sandi
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kata sandi berhasil diganti')),
    );
    Navigator.pop(context);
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
              // Header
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
                  const Text(
                    'Ganti kata sandi',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Form
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _field(
                        label: 'Kata sandi lama',
                        controller: _lamaCtrl,
                        lihat: _lihatLama,
                        onToggle: () =>
                            setState(() => _lihatLama = !_lihatLama),
                        error: _errLama,
                      ),
                      const SizedBox(height: 16),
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

              // Tombol simpan
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _simpan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _purple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Simpan sandi baru',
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