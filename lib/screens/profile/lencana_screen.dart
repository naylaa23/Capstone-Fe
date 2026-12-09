import 'package:flutter/material.dart';

/// Satu lencana. [progres] (0.0 - 1.0) dipakai kalau belum didapat.
class _Lencana {
  final String judul;
  final String keterangan;
  final IconData ikon;
  final Color warnaKartu; // latar kartu saat sudah didapat
  final Color warnaIkon; // lingkaran ikon saat sudah didapat
  final bool didapat;
  final double progres;

  const _Lencana({
    required this.judul,
    required this.keterangan,
    required this.ikon,
    required this.warnaKartu,
    required this.warnaIkon,
    required this.didapat,
    this.progres = 0,
  });
}

/// Layar daftar lencana (pencapaian) anak.
class LencanaScreen extends StatelessWidget {
  const LencanaScreen({super.key});

  static const Color _background = Color(0xFFFFF3D6);
  static const Color _navy = Color(0xFF231A4A);
  static const Color _abuTeks = Color(0xFF7A7595);
  static const Color _hijauTeks = Color(0xFF1E9E4A);
  static const Color _pinkBar = Color(0xFFF86FA8);

  // Warna kartu yang masih terkunci
  static const Color _kunciBg = Color(0xFFEFEBFA);
  static const Color _kunciIkonBg = Color(0xFFD6D0EC);
  static const Color _kunciIkon = Color(0xFF8E89A9);
  static const Color _kunciJudul = Color(0xFF6F6A8C);
  static const Color _bar = Color(0xFFE1DBF2);

  // DATA CONTOH. Ganti dengan data asli (ProgressProvider / server) nanti.
  static const List<_Lencana> _daftar = [
    _Lencana(
      judul: 'Pembaca Pemula',
      keterangan: 'Selesai 1 halaman Iqro',
      ikon: Icons.menu_book_rounded,
      warnaKartu: Color(0xFFCDF2DD),
      warnaIkon: Color(0xFF3CC47C),
      didapat: true,
    ),
    _Lencana(
      judul: 'Tulisan Rapi',
      keterangan: 'Dapat 3 bintang menulis',
      ikon: Icons.edit_rounded,
      warnaKartu: Color(0xFFFFD6E6),
      warnaIkon: Color(0xFFF86FA8),
      didapat: true,
    ),
    _Lencana(
      judul: 'Bintang 10',
      keterangan: 'Kumpulkan 10 bintang',
      ikon: Icons.star_rounded,
      warnaKartu: Color(0xFFFFE9A8),
      warnaIkon: Color(0xFFFFC21F),
      didapat: true,
    ),
    _Lencana(
      judul: 'Juara Kuis',
      keterangan: 'Selesaikan 10 level Kuis',
      ikon: Icons.lock_rounded,
      warnaKartu: _kunciBg,
      warnaIkon: _kunciIkonBg,
      didapat: false,
      progres: 0.15,
    ),
    _Lencana(
      judul: 'Iqro 1 Tamat',
      keterangan: 'Baca 32 halaman Jilid 1',
      ikon: Icons.lock_rounded,
      warnaKartu: _kunciBg,
      warnaIkon: _kunciIkonBg,
      didapat: false,
      progres: 0.1,
    ),
    _Lencana(
      judul: 'Rajin Belajar',
      keterangan: 'Belajar 7 hari berturut-turut',
      ikon: Icons.lock_rounded,
      warnaKartu: _kunciBg,
      warnaIkon: _kunciIkonBg,
      didapat: false,
      progres: 0.12,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final didapat = _daftar.where((l) => l.didapat).length;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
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
                        child:
                            Icon(Icons.chevron_left, size: 26, color: _navy),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Text(
                    'Lencana',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Text(
                '$didapat dari ${_daftar.length} lencana didapat',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _abuTeks,
                ),
              ),
              const SizedBox(height: 12),

              // Kartu lencana, 2 kolom
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.0,
                  padding: EdgeInsets.zero,
                  children: [for (final l in _daftar) _kartu(l)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kartu(_Lencana l) {
    final aktif = l.didapat;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      decoration: BoxDecoration(
        color: l.warnaKartu,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Lingkaran ikon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: l.warnaIkon,
              shape: BoxShape.circle,
            ),
            child: Icon(
              l.ikon,
              size: 24,
              color: aktif ? Colors.white : _kunciIkon,
            ),
          ),
          const SizedBox(height: 10),

          // Judul
          Text(
            l.judul,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: aktif ? _navy : _kunciJudul,
            ),
          ),
          const SizedBox(height: 3),

          // Keterangan
          Text(
            l.keterangan,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9,
              height: 1.3,
              fontWeight: FontWeight.w500,
              color: _abuTeks,
            ),
          ),
          const SizedBox(height: 10),

          // Status: "Didapat" atau bar progres
          if (aktif)
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_rounded, size: 14, color: _hijauTeks),
                SizedBox(width: 4),
                Text(
                  'Didapat',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: _hijauTeks,
                  ),
                ),
              ],
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: l.progres,
                minHeight: 6,
                backgroundColor: _bar,
                valueColor: const AlwaysStoppedAnimation<Color>(_pinkBar),
              ),
            ),
        ],
      ),
    );
  }
}