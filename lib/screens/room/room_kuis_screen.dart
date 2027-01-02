import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_session.dart';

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

class RoomKuisScreen extends StatefulWidget {
  const RoomKuisScreen({super.key});

  @override
  State<RoomKuisScreen> createState() => _RoomKuisScreenState();
}

class _RoomKuisScreenState extends State<RoomKuisScreen> {
  static const String _baseUrl = 'https://qalamku.strkom.id/api';

  static const Color _bg = Color(0xFFFFF3D6);
  static const Color _purple = Color(0xFF4B2BBF);
  static const Color _purpleMid = Color(0xFF9B7BE8);
  static const Color _purpleLight = Color(0xFFC9BDF2);
  static const Color _textDark = Color(0xFF1F1B3A);

  static const Color _emas = Color(0xFFFFD04D);
  static const Color _perak = Color(0xFFD5D2EA);
  static const Color _perunggu = Color(0xFFF2B48A);

  static const _avatarPalette = [
    Color(0xFFFFD04D),
    Color(0xFFF7B3CF),
    Color(0xFF6EA8FF),
    Color(0xFF4CD08A),
    Color(0xFFC9BDF2),
  ];

  bool _mingguIni = true;
  bool _loading = true;
  String? _errorMsg;

  List _top3 = [];
  List _others = [];
  _RankItem? _me;
  bool _meTerlihatMinggu = false; // kamu sudah ada di podium atau daftar

  int _jumlahPemain = 0;
  List _semuaWaktu = [];
  _RankItem? _meSemua;
  bool _meTerlihatSemua = false; // kamu sudah ada di daftar "Semua waktu"

  @override
  void initState() {
    super.initState();
    _fetchLeaderboards();
  }

  Color _pickAvatarColor(int index, {bool isMe = false}) {
    if (isMe) return const Color(0xFF4CD08A);
    return _avatarPalette[index % _avatarPalette.length];
  }

  String _getInitial(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed[0].toUpperCase();
  }

  /// True kalau pengguna saat ini sudah tampil di [daftar]
  /// (supaya baris "peringkatmu" di bawah tidak dobel).
  bool _adaDiDaftar(List daftar, Map? me) {
    if (me == null) return false;
    for (final e in daftar) {
      final Map m = e as Map;
      if (m['isCurrentUser'] == true) return true;
      if (m['rank'] != null &&
          m['rank'] == me['rank'] &&
          m['fullName'] == me['fullName']) {
        return true;
      }
    }
    return false;
  }

  Future _requestPeriod(
    String token,
    String period,
  ) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/quiz/leaderboard?period=$period'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'ngrok-skip-browser-warning': 'true',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map;
    }
    throw Exception('Gagal memuat peringkat ($period): ${response.statusCode}');
  }

  Future<void> _fetchLeaderboards() async {
    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? ApiSession.accessToken;

      final results = await Future.wait([
        _requestPeriod(token, 'weekly'),
        _requestPeriod(token, 'all'),
      ]);

      if (!mounted) return;

      final weeklyJson = results[0];
      final allJson = results[1];

      final List weeklyList = (weeklyJson['leaderboard'] as List?) ?? [];
      final Map? weeklyMeMap = weeklyJson['currentUser'] as Map?;

      final List parsedTop3 = [];
      final List parsedOthers = [];

      for (int i = 0; i < weeklyList.length; i++) {
        final item = weeklyList[i] as Map;
        final bool isMe = item['isCurrentUser'] == true;
        final String rawName = item['fullName']?.toString() ?? 'Pengguna';
        final String displayName = isMe ? '$rawName (kamu)' : rawName;
        final int rank = (item['rank'] as num?)?.toInt() ?? (i + 1);
        final int score = (item['totalScore'] as num?)?.toInt() ?? 0;
        final int level = (item['currentLevel'] as num?)?.toInt() ?? 1;
        final Color color = _pickAvatarColor(i, isMe: isMe);

        if (i < 3) {
          parsedTop3.add(
            _Player(
              nama: displayName,
              inisial: _getInitial(rawName),
              poin: score,
              warna: color,
            ),
          );
        } else {
          parsedOthers.add(
            _RankItem(
              rank: rank,
              nama: displayName,
              inisial: _getInitial(rawName),
              level: level,
              poin: score,
              warna: color,
            ),
          );
        }
      }

      _RankItem? parsedWeeklyMe;
      if (weeklyMeMap != null) {
        final String rawName = weeklyMeMap['fullName']?.toString() ?? 'Kamu';
        parsedWeeklyMe = _RankItem(
          rank: (weeklyMeMap['rank'] as num?)?.toInt() ?? 1,
          nama: '$rawName (kamu)',
          inisial: _getInitial(rawName),
          level: (weeklyMeMap['currentLevel'] as num?)?.toInt() ?? 1,
          poin: (weeklyMeMap['totalScore'] as num?)?.toInt() ?? 0,
          warna: const Color(0xFF4CD08A),
        );
      }

      final List allList = (allJson['leaderboard'] as List?) ?? [];
      final Map? allMeMap = allJson['currentUser'] as Map?;

      final List parsedAll = [];
      for (int i = 0; i < allList.length; i++) {
        final item = allList[i] as Map;
        final bool isMe = item['isCurrentUser'] == true;
        final String rawName = item['fullName']?.toString() ?? 'Pengguna';
        final String displayName = isMe ? '$rawName (kamu)' : rawName;

        parsedAll.add(
          _RankItem(
            rank: (item['rank'] as num?)?.toInt() ?? (i + 1),
            nama: displayName,
            inisial: _getInitial(rawName),
            level: (item['currentLevel'] as num?)?.toInt() ?? 1,
            poin: (item['totalScore'] as num?)?.toInt() ?? 0,
            warna: _pickAvatarColor(i, isMe: isMe),
          ),
        );
      }

      _RankItem? parsedAllMe;
      if (allMeMap != null) {
        final String rawName = allMeMap['fullName']?.toString() ?? 'Kamu';
        parsedAllMe = _RankItem(
          rank: (allMeMap['rank'] as num?)?.toInt() ?? 1,
          nama: '$rawName (kamu)',
          inisial: _getInitial(rawName),
          level: (allMeMap['currentLevel'] as num?)?.toInt() ?? 1,
          poin: (allMeMap['totalScore'] as num?)?.toInt() ?? 0,
          warna: const Color(0xFF4CD08A),
        );
      }

      setState(() {
        _top3 = parsedTop3;
        _others = parsedOthers;
        _me = parsedWeeklyMe;
        _meTerlihatMinggu = _adaDiDaftar(weeklyList, weeklyMeMap);
        _semuaWaktu = parsedAll;
        _meSemua = parsedAllMe;
        _meTerlihatSemua = _adaDiDaftar(allList, allMeMap);
        _jumlahPemain =
            (allJson['totalPlayers'] as num?)?.toInt() ?? parsedAll.length;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMsg = 'Gagal memuat Room Peringkat: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _bg,
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchLeaderboards,
          color: _purple,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Room Peringkat',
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
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: Center(
                      child: CircularProgressIndicator(color: _purple),
                    ),
                  )
                else if (_errorMsg != null)
                  _buildErrorState()
                else if (_mingguIni) ...[
                  _buildPodium(),
                  if (_others.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildList(),
                  ],
                  // Baris "peringkatmu" hanya kalau kamu belum terlihat di atas
                  if (_me != null && !_meTerlihatMinggu) ...[
                    const SizedBox(height: 14),
                    _buildMyRank(),
                  ],
                ] else ...[
                  _buildListSemua(),
                  if (_meSemua != null && !_meTerlihatSemua) ...[
                    const SizedBox(height: 14),
                    _buildMyRankSemua(),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Text(
              _errorMsg!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _fetchLeaderboards,
              style: ElevatedButton.styleFrom(
                backgroundColor: _purple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _toggleItem(
            'Minggu ini',
            _mingguIni,
            () => setState(() => _mingguIni = true),
          ),
          _toggleItem(
            'Semua waktu',
            !_mingguIni,
            () => setState(() => _mingguIni = false),
          ),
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

  Widget _buildPodium() {
    if (_top3.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          'Belum ada peserta kuis minggu ini.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
        ),
      );
    }

    final _Player first = _top3[0] as _Player;
    final _Player? second = _top3.length > 1 ? (_top3[1] as _Player) : null;
    final _Player? third = _top3.length > 2 ? (_top3[2] as _Player) : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: second != null
              ? _podiumColumn(second, 2, 56, _purpleLight)
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _podiumColumn(first, 1, 84, _purpleMid, crown: true),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: third != null
              ? _podiumColumn(third, 3, 40, _purpleLight)
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _podiumColumn(
    _Player p,
    int rank,
    double height,
    Color color, {
    bool crown = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (crown) const Text('👑', style: TextStyle(fontSize: 22)),
        _avatar(p.inisial, p.warna, size: crown ? 52 : 44),
        const SizedBox(height: 6),
        Text(
          p.nama,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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

  Widget _buildList() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: _others.map((e) => _rankRow(e as _RankItem)).toList(),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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

  Widget _buildMyRank() {
    if (_me == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE6DEFA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _purple, width: 1.5),
      ),
      child: _rankRow(_me!),
    );
  }

  Widget _buildListSemua() {
    if (_semuaWaktu.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFAEE),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          'Belum ada data skor kuis.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAEE),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children:
            _semuaWaktu.map((e) => _rankRowSemua(e as _RankItem)).toList(),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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

  Widget _buildMyRankSemua() {
    if (_meSemua == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE6DEFA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _purple, width: 1.5),
      ),
      child: _rankRowSemua(_meSemua!),
    );
  }

  String _formatPoin(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }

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
