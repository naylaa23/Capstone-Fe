import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Satu pilihan avatar: gambar dari asset + warna latar lingkaran.
class AvatarPilihan {
  final String asset;
  final Color warna;

  const AvatarPilihan({required this.asset, required this.warna});
}

/// Daftar avatar bawaan, urut dari kiri atas ke kanan bawah (grid 3x3).
/// Ganti nama file sesuai gambar di folder assets kamu.
const List<AvatarPilihan> daftarAvatar = [
  AvatarPilihan(asset: 'assets/images/avatars/burung_hantu.svg', warna: Color(0xFF6BD3C8)),
  AvatarPilihan(asset: 'assets/images/avatars/kucing.svg', warna: Color(0xFFFFD04D)),
  AvatarPilihan(asset: 'assets/images/avatars/kelinci.svg', warna: Color(0xFFF7B3CF)),
  AvatarPilihan(asset: 'assets/images/avatars/rubah.svg', warna: Color(0xFFFF9A4D)),
  AvatarPilihan(asset: 'assets/images/avatars/panda.svg', warna: Color(0xFFA9D4FF)),
  AvatarPilihan(asset: 'assets/images/avatars/katak.svg', warna: Color(0xFF8EE3A0)),
  AvatarPilihan(asset: 'assets/images/avatars/singa.svg', warna: Color(0xFFFFCB5C)),
  AvatarPilihan(asset: 'assets/images/avatars/harimau.svg', warna: Color(0xFFFFA95C)),
  AvatarPilihan(asset: 'assets/images/avatars/pinguin.svg', warna: Color(0xFFC9B6F5)),
];

/// Menampilkan lembar "Pilih avatar" dari bawah layar.
///
/// [terpilih] path asset avatar yang sedang dipakai (langsung tercentang).
/// Hasil: path asset avatar yang dipilih, atau null kalau dibatalkan / ditutup.
Future<String?> tampilkanPilihAvatar(
  BuildContext context, {
  String? terpilih,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x8C231A4A),
    builder: (_) => _LembarPilihAvatar(terpilihAwal: terpilih),
  );
}

class _LembarPilihAvatar extends StatefulWidget {
  final String? terpilihAwal;

  const _LembarPilihAvatar({this.terpilihAwal});

  @override
  State<_LembarPilihAvatar> createState() => _LembarPilihAvatarState();
}

class _LembarPilihAvatarState extends State<_LembarPilihAvatar> {
  static const Color _navy = Color(0xFF231A4A);
  static const Color _abuTeks = Color(0xFF7A7595);
  static const Color _ungu = Color(0xFF4A2BB8);
  static const Color _garis = Color(0xFFD9D4E8);

  String? _terpilih;

  @override
  void initState() {
    super.initState();
    _terpilih = widget.terpilihAwal;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      // Batasi tinggi sheet maksimal 90% layar
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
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

              // Judul + petunjuk
              const Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'Pilih avatar',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                  Spacer(),
                  Text(
                    'Ketuk untuk memilih',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: _abuTeks,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Grid 3 x 3: satu-satunya bagian yang bisa di-scroll
              Flexible(
                child: SingleChildScrollView(
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: daftarAvatar.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 18,
                      crossAxisSpacing: 18,
                      childAspectRatio: 1,
                    ),
                    itemBuilder: (_, i) => _itemAvatar(daftarAvatar[i]),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Tombol bawah (selalu terlihat)
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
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
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w800),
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
                        onPressed: _terpilih == null
                            ? null
                            : () => Navigator.pop(context, _terpilih),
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
                        child: const Text(
                          'Pakai avatar ini',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Satu avatar: lingkaran berwarna + gambar. Yang dipilih diberi cincin
  // ungu dan lencana centang di pojok kanan bawah.
  Widget _itemAvatar(AvatarPilihan a) {
    final dipilih = a.asset == _terpilih;

    return GestureDetector(
      onTap: () => setState(() => _terpilih = a.asset),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: dipilih ? _ungu : Colors.transparent,
                  width: 3,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: a.warna,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: SvgPicture.asset(
                      a.asset,
                      fit: BoxFit.contain,
                      // Kalau file gambar belum ada, tampil ikon hewan
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.pets_rounded,
                        size: 32,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (dipilih)
            Positioned(
              right: 0,
              bottom: 2,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: _ungu,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}