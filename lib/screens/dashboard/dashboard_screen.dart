import 'package:flutter/material.dart';
import '../writing/kuis/kuis_level_screen.dart';
import '../writing/iqro_jilid_screen.dart';
import '../writing/menulis/area_menulis_screen.dart';
import '../room/room_kuis_screen.dart';
import '../profile/profil_screen.dart';

/// Layar utama dengan bar navigasi bawah: Beranda, Room, Profil.
class DashboardScreen extends StatefulWidget {
  final String nama;

  const DashboardScreen({super.key, this.nama = 'Ferdi Saputra'});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const Color _background = Color(0xFFFFF3D6);

  final GlobalKey _profilKey = GlobalKey();
  int _tab = 0; // 0 = Beranda, 1 = Room, 2 = Profil

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      // IndexedStack menjaga isi tiap tab tetap hidup saat berpindah tab
      body: IndexedStack(
        index: _tab,
        children: [
          _BerandaTab(nama: widget.nama),
          const RoomKuisScreen(),
          ProfilScreen(key: _profilKey),
        ],
      ),
      bottomNavigationBar: _BarNavigasi(
        indeks: _tab,
        onPilih: (i) {
          setState(() => _tab = i);
          if (i == 2) {
            (_profilKey.currentState as ProfilScreenState?)?.refresh();
          }
        },
      ),
    );
  }
}

// ---------------------------------------------------------------
// Bar navigasi bawah
// ---------------------------------------------------------------
class _BarNavigasi extends StatelessWidget {
  final int indeks;
  final ValueChanged<int> onPilih;

  const _BarNavigasi({required this.indeks, required this.onPilih});

  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _purpleDark = Color(0xFF4A2BB8);
  static const Color _aktifBg = Color(0xFFE6DDFB);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              _item(0, Icons.home_outlined, Icons.home_rounded, 'Beranda'),
              _item(1, Icons.emoji_events_outlined, Icons.emoji_events_rounded,
                  'Room'),
              _item(2, Icons.person_outline_rounded, Icons.person_rounded,
                  'Profil'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(int i, IconData ikon, IconData ikonAktif, String label) {
    final aktif = indeks == i;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onPilih(i),
        // Row (bukan Center) supaya tinggi tab hanya setinggi isinya
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: aktif ? _aktifBg : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    aktif ? ikonAktif : ikon,
                    size: 24,
                    color: aktif ? _purpleDark : _navy,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: aktif ? FontWeight.w800 : FontWeight.w600,
                      color: aktif ? _purpleDark : _navy,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Isi tab Beranda
// ---------------------------------------------------------------
class _BerandaTab extends StatelessWidget {
  final String nama;

  const _BerandaTab({required this.nama});

  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _orange = Color(0xFFFF9A4D);
  static const Color _green = Color(0xFF4CD787);
  static const Color _purple = Color(0xFFB39DFA);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Image.asset(
                  'assets/images/logo dashboard.png',
                  width: 55,
                  height: 55,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 17),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selamat datang,',
                      style: TextStyle(fontSize: 17, color: _navy),
                    ),
                    Text(
                      'Halo, $nama!',
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 44), // jarak ke "Mau belajar apa hari ini?"

            const Text(
              'Mau belajar apa hari ini?',
              style: TextStyle(fontSize: 15, color: _navy),
            ),
            const SizedBox(height: 12),

            // Menu
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _MenuCard(
                      color: _orange,
                      title: 'Membaca\nIqro',
                      subtitle: 'Jilid 1 dan 2, ada suara',
                      icon: const _IkonMenu(
                        asset: 'assets/images/ikon_iqro.png',
                        cadangan: Icon(Icons.menu_book_rounded,
                            size: 40, color: _orange),
                      ),
                      // Buka layar "Pilih jilid" dulu, bukan langsung Jilid 1
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const IqroJilidScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _MenuCard(
                      color: _green,
                      title: 'Menulis',
                      subtitle: 'Tulis di layar, dapat bintang',
                      icon: const _IkonMenu(
                        asset: 'assets/images/ikon_menulis.png',
                        cadangan: Icon(Icons.edit_rounded,
                            size: 40, color: _green),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AreaMenulisScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _MenuCard(
                      color: _purple,
                      title: 'Kuis',
                      subtitle: '10 level huruf sambung',
                      icon: const _IkonMenu(
                        asset: 'assets/images/ikon_kuis.png',
                        cadangan: Text(
                          '?',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: _navy,
                          ),
                        ),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const QuizLevelsScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ikon menu dari gambar. Kalau file gambarnya belum ada,
/// otomatis memakai [cadangan] (ikon bawaan) supaya aplikasi tidak error.
class _IkonMenu extends StatelessWidget {
  final String asset;
  final Widget cadangan;

  const _IkonMenu({required this.asset, required this.cadangan});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: 46,
      height: 46,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => cadangan,
    );
  }
}

class _MenuCard extends StatelessWidget {
  final Color color;
  final String title;
  final String subtitle;
  final Widget icon;
  final VoidCallback onTap;

  const _MenuCard({
    required this.color,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  static const Color _navy = Color(0xFF2A1B6B);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            children: [
              // Kotak ikon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(child: icon),
              ),
              const SizedBox(width: 14),

              // Judul + subjudul
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 22,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 13, color: _navy),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Tombol Mulai
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Mulai',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _navy,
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