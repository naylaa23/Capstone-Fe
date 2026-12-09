import 'package:flutter/material.dart';

class RoomKuisScreen extends StatefulWidget {
  const RoomKuisScreen({super.key});

  @override
  State<RoomKuisScreen> createState() => _RoomKuisScreenState();
}

class _RoomKuisScreenState extends State<RoomKuisScreen> {
  static const Color _bg = Color(0xFFFFF3D6);
  static const Color _purple = Color(0xFF4B2BBF);
  static const Color _purpleMid = Color(0xFF9B7BE8);
  static const Color _purpleLight = Color(0xFFC9BDF2);
  static const Color _textDark = Color(0xFF1F1B3A);

  // Warna medali peringkat 1-3 di tampilan "Semua waktu"
  static const Color _emas = Color(0xFFFFD04D);
  static const Color _perak = Color(0xFFD5D2EA);
  static const Color _perunggu = Color(0xFFF2B48A);

  bool _mingguIni = true;

  //  ganti dengan data dari provider/API
  final List<_Player> _top3 = const [
    _Player(nama: 'Fatimah', inisial: 'F', poin: 950, warna: Color(0xFFFFD04D)),
    _Player(nama: 'Zahra', inisial: 'Z', poin: 820, warna: Color(0xFFF7B3CF)),
    _Player(nama: 'Umar', inisial: 'U', poin: 760, warna: Color(0xFF6EA8FF)),
  ];

  final List<_RankItem> _others = const [
    _RankItem(rank: 4, nama: 'Hasan', inisial: 'H', level: 6, poin: 640, warna: Color(0xFFFFD04D)),
    _RankItem(rank: 5, nama: 'Khadijah', inisial: 'K', level: 5, poin: 580, warna: Color(0xFFF7B3CF)),
    _RankItem(rank: 6, nama: 'Yusuf', inisial: 'Y', level: 4, poin: 470, warna: Color(0xFF6EA8FF)),
  ];

  final _RankItem _me = const _RankItem(
    rank: 9,
    nama: 'Aisyah (kamu)',
    inisial: 'A',
    level: 3,
    poin: 310,
    warna: Color(0xFF4CD08A),
  );

  // ---------- Data tampilan "Semua waktu" ----------
  //  ganti dengan data dari provider/API
  static const int _jumlahPemain = 24;

  final List<_RankItem> _semuaWaktu = const [
    _RankItem(rank: 1, nama: 'Zahra', inisial: 'Z', level: 10, poin: 2450, warna: Color(0xFFF7B3CF)),
    _RankItem(rank: 2, nama: 'Fatimah', inisial: 'F', level: 10, poin: 2310, warna: Color(0xFFF7B3CF)),
    _RankItem(rank: 3, nama: 'Hasan', inisial: 'H', level: 9, poin: 1980, warna: Color(0xFFFFD04D)),
    _RankItem(rank: 4, nama: 'Umar', inisial: 'U', level: 8, poin: 1720, warna: Color(0xFF6EA8FF)),
    _RankItem(rank: 5, nama: 'Khadijah', inisial: 'K', level: 8, poin: 1540, warna: Color(0xFFF7B3CF)),
    _RankItem(rank: 6, nama: 'Yusuf', inisial: 'Y', level: 7, poin: 1260, warna: Color(0xFF6EA8FF)),
    _RankItem(rank: 7, nama: 'Maryam', inisial: 'M', level: 7, poin: 1120, warna: Color(0xFF4CD08A)),
    _RankItem(rank: 8, nama: 'Bilal', inisial: 'B', level: 6, poin: 980, warna: Color(0xFFC9BDF2)),
    _RankItem(rank: 9, nama: 'Zaid', inisial: 'Z', level: 5, poin: 870, warna: Color(0xFFFFD04D)),
  ];

  final _RankItem _meSemua = const _RankItem(
    rank: 14,
    nama: 'Aisyah (kamu)',
    inisial: 'A',
    level: 3,
    poin: 410,
    warna: Color(0xFF4CD08A),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _bg,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Room Kuis',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: _purple,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _mingguIni
                    ? 'Peringkat dari skor Kuis huruf sambung'
                    : 'Total poin sejak awal · $_jumlahPemain pemain',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 16),
              _buildToggle(),
              const SizedBox(height: 20),
              if (_mingguIni) ...[
                _buildPodium(),
                const SizedBox(height: 16),
                _buildList(),
                const SizedBox(height: 14),
                _buildMyRank(),
              ] else ...[
                _buildListSemua(),
                const SizedBox(height: 14),
                _buildMyRankSemua(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Toggle Minggu ini / Semua waktu ----------
  Widget _buildToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _toggleItem('Minggu ini', _mingguIni, () => setState(() => _mingguIni = true)),
          _toggleItem('Semua waktu', !_mingguIni, () => setState(() => _mingguIni = false)),
        ],
      ),
    );
  }

  Widget _toggleItem(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: active ? _purple : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : _textDark,
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Podium ----------
  Widget _buildPodium() {
    final first = _top3[0];
    final second = _top3[1];
    final third = _top3[2];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: _podiumColumn(second, 2, 56, _purpleLight)),
        const SizedBox(width: 8),
        Expanded(child: _podiumColumn(first, 1, 84, _purpleMid, crown: true)),
        const SizedBox(width: 8),
        Expanded(child: _podiumColumn(third, 3, 40, _purpleLight)),
      ],
    );
  }

  Widget _podiumColumn(_Player p, int rank, double height, Color color,
      {bool crown = false}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (crown) const Text('👑', style: TextStyle(fontSize: 22)),
        _avatar(p.inisial, p.warna, size: crown ? 52 : 44),
        const SizedBox(height: 6),
        Text(
          p.nama,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _textDark,
          ),
        ),
        Text(
          '${p.poin} poin',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
        ),
        const SizedBox(height: 8),
        Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          ),
          alignment: Alignment.center,
          child: Text(
            '$rank',
            style: TextStyle(
              fontSize: crown ? 28 : 22,
              fontWeight: FontWeight.w800,
              color: crown ? Colors.white : _purple,
            ),
          ),
        ),
      ],
    );
  }

  // ---------- List peringkat 4+ ----------
  Widget _buildList() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: _others.map((e) => _rankRow(e)).toList(),
      ),
    );
  }

  Widget _rankRow(_RankItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              '${item.rank}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _textDark,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _avatar(item.inisial, item.warna, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Level ${item.level} dari 10',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Text(
            '${item.poin}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _textDark,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Peringkat kamu ----------
  Widget _buildMyRank() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE6DEFA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _purple, width: 1.5),
      ),
      child: _rankRow(_me),
    );
  }

  // =====================================================================
  //  TAMPILAN "SEMUA WAKTU"
  // =====================================================================

  // Daftar peringkat 1..N (peringkat 1-3 pakai lencana medali)
  Widget _buildListSemua() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAEE),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: _semuaWaktu.map((e) => _rankRowSemua(e)).toList(),
      ),
    );
  }

  Widget _rankRowSemua(_RankItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(width: 28, child: _penandaRank(item.rank)),
          const SizedBox(width: 6),
          _avatar(item.inisial, item.warna, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Level ${item.level} dari 10',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Text(
            _formatPoin(item.poin),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _textDark,
            ),
          ),
        ],
      ),
    );
  }

  // Peringkat 1-3: lencana medali (emas/perak/perunggu). Lainnya: angka biasa.
  Widget _penandaRank(int rank) {
    final Color? medali = switch (rank) {
      1 => _emas,
      2 => _perak,
      3 => _perunggu,
      _ => null,
    };

    if (medali == null) {
      return Text(
        '$rank',
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: _textDark,
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(color: medali, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text(
          '$rank',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: _textDark,
          ),
        ),
      ),
    );
  }

  // Peringkat kamu di tampilan "Semua waktu"
  Widget _buildMyRankSemua() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE6DEFA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _purple, width: 1.5),
      ),
      child: _rankRowSemua(_meSemua),
    );
  }

  // 2450 -> "2.450" (pemisah ribuan gaya Indonesia)
  String _formatPoin(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  // ---------- Avatar ----------
  Widget _avatar(String inisial, Color color, {double size = 40}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        inisial,
        style: TextStyle(
          fontSize: size * 0.4,
          fontWeight: FontWeight.w700,
          color: _textDark,
        ),
      ),
    );
  }
}

// ---------- Model sederhana (pindahkan ke lib/models kalau perlu) ----------
class _Player {
  final String nama;
  final String inisial;
  final int poin;
  final Color warna;
  const _Player({
    required this.nama,
    required this.inisial,
    required this.poin,
    required this.warna,
  });
}

class _RankItem {
  final int rank;
  final String nama;
  final String inisial;
  final int level;
  final int poin;
  final Color warna;
  const _RankItem({
    required this.rank,
    required this.nama,
    required this.inisial,
    required this.level,
    required this.poin,
    required this.warna,
  });
}