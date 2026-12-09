import 'package:flutter/material.dart';

/// Data satu foto di galeri (contoh berupa ilustrasi).
class _Foto {
  final Color latar;
  final Color bukit;
  final Color matahari;
  final Color? badan; // null = tanpa gambar orang

  const _Foto(this.latar, this.bukit, this.matahari, {this.badan});
}

/// Layar memilih foto dari galeri.
/// Menutup layar dengan Navigator.pop(context, hasil):
/// - nomor foto yang dipilih (0, 1, 2, ...), atau
/// - [PilihGaleriScreen.kamera] kalau anak mengetuk kotak "Kamera".
/// Hasilnya null kalau dibatalkan.
class PilihGaleriScreen extends StatefulWidget {
  /// Nilai yang dikirim balik kalau anak memilih kotak "Kamera".
  static const int kamera = -1;

  const PilihGaleriScreen({super.key});

  @override
  State<PilihGaleriScreen> createState() => _PilihGaleriScreenState();
}

class _PilihGaleriScreenState extends State<PilihGaleriScreen> {
  static const Color _background = Color(0xFFFFF3D6);
  static const Color _navy = Color(0xFF231A4A);
  static const Color _purple = Color(0xFF6C3FD6);
  static const Color _purpleDark = Color(0xFF4A2BB8);
  static const Color _oranye = Color(0xFFFF9A4D);
  static const Color _garis = Color(0xFFD9D4E8);

  static const Color _kulit = Color(0xFFFFD1A6);
  static const Color _rambut = Color(0xFF3A2A2A);

  // Nama album di menu "Semua foto" (contoh)
  static const List<String> _album = [
    'Semua foto',
    'Kamera',
    'Unduhan',
    'Favorit',
  ];

  // DATA CONTOH. Ganti dengan foto asli dari galeri HP nanti.
  static const List<_Foto> _foto = [
    _Foto(Color(0xFFFFDDB8), Color(0xFFF0A267), Color(0xFFFFC857),
        badan: Color(0xFF3B5BA9)),
    _Foto(Color(0xFFFFCFE0), Color(0xFFEBA3C2), Color(0xFFFFC857)),
    _Foto(Color(0xFFD9D0FA), Color(0xFFA894E3), Color(0xFFFFE08A)),
    _Foto(Color(0xFFCFE6FA), Color(0xFF72AFE6), Color(0xFFFFC857),
        badan: Color(0xFF3B5BA9)),
    _Foto(Color(0xFFE3F2C9), Color(0xFF8BCB55), Color(0xFFFFE08A)),
    _Foto(Color(0xFFBFE3F2), Color(0xFF8BCB55), Color(0xFFFFC857)),
    _Foto(Color(0xFFFFDDB8), Color(0xFFF0A267), Color(0xFFFFC857),
        badan: Color(0xFFF0A267)),
    _Foto(Color(0xFFFFCFE0), Color(0xFFEBA3C2), Color(0xFFFFC857)),
    _Foto(Color(0xFFD9D0FA), Color(0xFFA894E3), Color(0xFFFFE08A)),
    _Foto(Color(0xFFCFE6FA), Color(0xFF72AFE6), Color(0xFFFFC857),
        badan: Color(0xFF3B5BA9)),
    _Foto(Color(0xFFE3F2C9), Color(0xFF8BCB55), Color(0xFFFFE08A)),
  ];

  String _albumDipilih = _album.first;
  int? _terpilih = 4; // nomor foto yang dipilih (null = belum ada)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(),
                    const SizedBox(height: 16),
                    _pilihAlbum(),
                    const SizedBox(height: 14),
                    Expanded(child: _grid()),
                  ],
                ),
              ),
            ),
            _barBawah(),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Navigator.maybePop(context),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.chevron_left, size: 26, color: _navy),
            ),
          ),
        ),
        const SizedBox(width: 14),
        const Text(
          'Pilih dari galeri',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: _navy,
          ),
        ),
      ],
    );
  }

  // Menu pilihan album: "Semua foto" dengan panah bawah
  Widget _pilihAlbum() {
    return Align(
      alignment: Alignment.centerLeft,
      child: PopupMenuButton<String>(
        onSelected: (nilai) => setState(() => _albumDipilih = nilai),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        itemBuilder: (_) => [
          for (final a in _album) PopupMenuItem(value: a, child: Text(a)),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _garis, width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _albumDipilih,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(width: 20),
              const Icon(Icons.keyboard_arrow_down_rounded,
                  size: 20, color: _navy),
            ],
          ),
        ),
      ),
    );
  }

  // Kotak "Kamera" di urutan pertama, lalu semua foto
  Widget _grid() {
    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1,
      ),
      itemCount: _foto.length + 1,
      itemBuilder: (_, i) {
        if (i == 0) return _kotakKamera();
        final nomor = i - 1;
        return _kotakFoto(nomor);
      },
    );
  }

  Widget _kotakKamera() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.pop(context, PilihGaleriScreen.kamera),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: _oranye,
              child: Icon(Icons.photo_camera_rounded,
                  size: 20, color: Colors.white),
            ),
            SizedBox(height: 8),
            Text(
              'Kamera',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kotakFoto(int nomor) {
    final dipilih = _terpilih == nomor;

    return GestureDetector(
      onTap: () => setState(() => _terpilih = nomor),
      child: Stack(
        children: [
          Positioned.fill(child: _gambar(_foto[nomor])),

          // Bingkai ungu + centang untuk foto yang dipilih
          if (dipilih) ...[
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _purple, width: 3),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 7,
              right: 7,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: _purple,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: const Icon(Icons.check_rounded,
                    size: 13, color: Colors.white),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Ilustrasi contoh: langit, matahari, bukit, dan (kadang) orang
  Widget _gambar(_Foto f) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          Positioned.fill(child: ColoredBox(color: f.latar)),
          // Matahari
          Positioned(
            top: 9,
            right: 10,
            child: Container(
              width: 14,
              height: 14,
              decoration:
                  BoxDecoration(color: f.matahari, shape: BoxShape.circle),
            ),
          ),
          // Bukit
          Positioned(
            left: -24,
            right: -24,
            bottom: -34,
            height: 80,
            child: ClipOval(child: ColoredBox(color: f.bukit)),
          ),
          // Orang
          if (f.badan != null) ...[
            Align(
              alignment: const Alignment(0, 1.0),
              child: Container(
                width: 58,
                height: 34,
                decoration: BoxDecoration(
                  color: f.badan,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(29)),
                ),
              ),
            ),
            const Align(
              alignment: Alignment(0, 0.1),
              child: SizedBox(
                width: 32,
                height: 34,
                child: Stack(
                  children: [
                    Positioned(
                      bottom: 0,
                      left: 2,
                      right: 2,
                      child: SizedBox(
                        height: 28,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _kulit,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: SizedBox(
                        height: 17,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _rambut,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Tombol Batal dan Lanjut di bawah
  Widget _barBawah() {
    final bisaLanjut = _terpilih != null;

    return Container(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 50,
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
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed:
                        bisaLanjut ? () => Navigator.pop(context, _terpilih) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _purpleDark,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFD6CDEE),
                      disabledForegroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Lanjut',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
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