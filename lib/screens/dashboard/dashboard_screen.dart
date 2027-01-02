import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/musik_service.dart';
import '../writing/kuis/kuis_level_screen.dart';
import '../writing/iqro_jilid_screen.dart';
import '../writing/menulis/area_menulis_screen.dart';
import '../room/room_kuis_screen.dart';
import '../profile/profil_screen.dart';

const Color _navy = Color(0xFF2A1B6B);

/// Gaya teks dashboard: font Baloo 2 sesuai desain.
TextStyle _baloo(
  double size, {
  FontWeight w = FontWeight.w500,
  Color c = _navy,
  double? height,
}) {
  return GoogleFonts.baloo2(
    fontSize: size,
    fontWeight: w,
    color: c,
    height: height,
  );
}

/// Memutar suara pendek sekali saat tombol "Mulai" ditekan.
/// Player dibuat baru tiap kali dan dilepas otomatis setelah selesai,
/// jadi tidak bentrok dengan musik dashboard.
Future<void> _suaraMulai(String berkas) async {
  // Hormati saklar "Musik" di Profil
  if (!MusikService.instance.aktif.value) return;

  final player = AudioPlayer();
  try {
    await player.setReleaseMode(ReleaseMode.release);
    await player.setVolume(0.8);
    player.onPlayerComplete.listen((_) => player.dispose());
    await player.play(AssetSource('audio/ui/$berkas'));
  } catch (e) {
    debugPrint('SUARA MULAI GAGAL ($berkas): $e');
    await player.dispose();
  }
}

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
    // MusikBeranda: musik bunyi saat dashboard tampil, berhenti saat
    // fitur lain dibuka, dan bunyi lagi saat kembali.
    return MusikBeranda(
      child: Scaffold(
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
                    style: _baloo(
                      12,
                      w: aktif ? FontWeight.w800 : FontWeight.w600,
                      c: aktif ? _purpleDark : _navy,
                      height: 1.2,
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

  static const Color _orange = Color(0xFFFF9A4D);
  static const Color _green = Color(0xFF4CD787);
  static const Color _purple = Color(0xFFB39DFA);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Image.asset(
                  'assets/images/logo dashboard.png',
                  width: 68,
                  height: 71,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat datang,',
                      style: _baloo(15, height: 1.15),
                    ),
                    Text(
                      'Halo, $nama!',
                      style: _baloo(23, w: FontWeight.w800, height: 1.15),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 34), // jarak ke "Mau belajar apa hari ini?"

            Text(
              'Mau belajar apa hari ini?',
              style: _baloo(14),
            ),
            const SizedBox(height: 14),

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
                        asset: 'assets/images/ikon membaca.png',
                        lebar: 56,
                        tinggi: 52,
                        cadangan: Icon(Icons.menu_book_rounded,
                            size: 40, color: _orange),
                      ),
                      // Buka layar "Pilih jilid" dulu, bukan langsung Jilid 1
                      onTap: () {
                        _suaraMulai('membaca.mp3');
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const IqroJilidScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    _MenuCard(
                      color: _green,
                      title: 'Menulis',
                      subtitle: 'Tulis di layar, dapat bintang',
                      icon: const _IkonMenu(
                        asset: 'assets/images/ikon menulis.png',
                        lebar: 45,
                        tinggi: 48,
                        cadangan: Icon(Icons.edit_rounded,
                            size: 40, color: _green),
                      ),
                      onTap: () {
                        _suaraMulai('menulis.mp3');
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AreaMenulisScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    _MenuCard(
                      color: _purple,
                      title: 'Kuis',
                      subtitle: '10 level huruf sambung',
                      icon: _IkonMenu(
                        asset: 'assets/images/ikon kuis.png',
                        lebar: 50,
                        tinggi: 52,
                        cadangan: Text(
                          '?',
                          style: _baloo(32, w: FontWeight.w800),
                        ),
                      ),
                      onTap: () {
                        _suaraMulai('kuis.mp3');
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const QuizLevelsScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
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

/// Ikon menu dari gambar (asset). Ukuran diatur per ikon supaya sama dengan
/// desain. Kalau file gambarnya belum ada, otomatis memakai [cadangan].
class _IkonMenu extends StatelessWidget {
  final String asset;
  final double lebar;
  final double tinggi;
  final Widget cadangan;

  const _IkonMenu({
    required this.asset,
    required this.lebar,
    required this.tinggi,
    required this.cadangan,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: lebar,
      height: tinggi,
      fit: BoxFit.contain,
      errorBuilder: (_, error, __) {
        debugPrint('IKON GAGAL DIMUAT: $asset -> $error');
        return cadangan;
      },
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

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: SizedBox(
          height: 116, // semua kartu sama tinggi, seperti desain
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 18, 0),
            child: Row(
              children: [
                // Kotak ikon putih 64x64, ilustrasi di tengahnya
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(child: icon),
                ),
                const SizedBox(width: 12),

                // Judul + subjudul
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: _baloo(26, w: FontWeight.w800, height: 1.1),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: _baloo(11, height: 1.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Tombol Mulai
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Mulai',
                    style: _baloo(14, w: FontWeight.w800, height: 1.3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}