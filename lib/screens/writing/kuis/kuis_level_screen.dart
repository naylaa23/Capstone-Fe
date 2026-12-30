import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/api_session.dart';
import '../../profile/lencana_trigger.dart';
import 'kuis_intro_screen.dart';
import 'kuis_selesai_dialog.dart';

class QuizLevelsScreen extends StatefulWidget {
  const QuizLevelsScreen({super.key});

  @override
  State<QuizLevelsScreen> createState() => _QuizLevelsScreenState();
}

class _QuizLevelsScreenState extends State<QuizLevelsScreen> {
  static const String _baseUrl = 'http://localhost:3000/api';

  static const Color _background = Color(0xFFFFF3D6);
  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _purple = Color(0xFF6C3FD6);
  static const Color _orange = Color(0xFFFF9A4D);
  static const Color _lilac = Color(0xFFB39DFA);
  static const Color _green = Color(0xFF4CD787);
  static const Color _pink = Color(0xFFFF8DB8);

  static const int _jumlahLevel = 10;
  static const String _kunciProgress = 'kuis_level_terbuka';
  static const int _bintangPerLevel = 1;
  static const int _maksBintangDialog = 5;

  int _jumlahBintang = 0;
  int _levelTerbuka = 1;

  static const List<_QuizGroup> _groups = [
    _QuizGroup(
      label: 'Bentuk awal',
      caption: 'Mengenali huruf di awal kata',
      color: _orange,
      levels: [1, 2, 3],
    ),
    _QuizGroup(
      label: 'Bentuk tengah',
      caption: 'Mengenali huruf di tengah kata',
      color: _lilac,
      levels: [4, 5],
    ),
    _QuizGroup(
      label: 'Bentuk akhir',
      caption: 'Termasuk huruf yang tidak menyambung',
      color: _green,
      levels: [6, 7],
    ),
    _QuizGroup(
      label: 'Kata sambung',
      caption: 'Level 10 pakai timer 20 detik',
      color: _pink,
      levels: [8, 9, 10],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _muatProgress();
  }

  Future<void> _muatProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final tersimpan = prefs.getInt(_kunciProgress) ?? 1;
    if (mounted) {
      setState(() => _levelTerbuka = tersimpan.clamp(1, _jumlahLevel));
    }

    try {
      final token = prefs.getString('access_token') ?? ApiSession.accessToken;
      if (token.isEmpty) return;

      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'ngrok-skip-browser-warning': 'true',
      };

      final responses = await Future.wait([
        http.get(Uri.parse('$_baseUrl/quiz/levels'), headers: headers),
        http.get(Uri.parse('$_baseUrl/users/me'), headers: headers),
      ]);

      if (!mounted) return;

      int unlockedLevel = _levelTerbuka;
      if (responses[0].statusCode == 200) {
        final List levels = jsonDecode(responses[0].body) as List;
        int maxUnlocked = 1;
        for (final item in levels) {
          final map = item as Map;
          if (map['isUnlocked'] == true) {
            final lvl = (map['level'] as num?)?.toInt() ?? 1;
            if (lvl > maxUnlocked) maxUnlocked = lvl;
          }
        }
        unlockedLevel = maxUnlocked.clamp(1, _jumlahLevel);
        await prefs.setInt(_kunciProgress, unlockedLevel);
      }

      int totalStars = _jumlahBintang;
      if (responses[1].statusCode == 200) {
        final Map profile = jsonDecode(responses[1].body) as Map;
        final Map stats = (profile['stats'] as Map?) ?? {};
        totalStars = (stats['stars'] as num?)?.toInt() ?? totalStars;
      }

      if (!mounted) return;
      setState(() {
        _levelTerbuka = unlockedLevel;
        _jumlahBintang = totalStars;
      });
    } catch (e) {
      debugPrint('ERROR _muatProgress kuis: $e');
    }
  }

  Future<void> _simpanProgress(int level) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kunciProgress, level);
  }

  Future<void> _onLevelTap(int level) async {
    if (level > _levelTerbuka) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selesaikan level sebelumnya dulu ya')),
      );
      return;
    }

    final selesai = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => KuisIntroScreen(level: level)),
    );

    debugPrint('KUIS: level $level kembali dengan hasil = $selesai');

    if (selesai == true && mounted) {
      if (level == _levelTerbuka && level < _jumlahLevel) {
        final berikutnya = level + 1;
        setState(() => _levelTerbuka = berikutnya);
        await _simpanProgress(berikutnya);
      }

      await _muatProgress();

      if (mounted && level == _jumlahLevel) {
        await _tampilkanKuisSelesai();
      }
    }
  }

  Future<void> _tampilkanKuisSelesai() async {
    const benar = _jumlahLevel;
    const bintangBaru = benar * _bintangPerLevel;
    final bintangTerisi =
        (benar / _jumlahLevel * _maksBintangDialog).round();
    final total = _jumlahBintang;

    final aksi = await tampilkanKuisSelesaiDialog(
      context,
      benar: benar,
      totalLevel: _jumlahLevel,
      bintang: bintangTerisi,
      bintangBaru: bintangBaru,
      totalBintang: total,
      maksBintang: _maksBintangDialog,
    );
    if (!mounted) return;

    if (aksi == KuisSelesaiAksi.mainLagi) {
      await _onLevelTap(1);
      return;
    }

    // Lencana muncul sekali setelah semua level kuis selesai
    await LencanaTrigger.bukaSekali(
      context: context,
      kunci: 'kuis_selesai',
      judul: 'Juara Kuis Huruf',
      keterangan: 'Kamu sudah menyelesaikan semua level kuis. Hebat sekali!',
      ikon: Icons.emoji_events_rounded,
      teksTombol: 'Lanjut',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                  const Expanded(
                    child: Text(
                      'Kuis',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: _purple,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 18, color: Color(0xFFFFB800)),
                        const SizedBox(width: 4),
                        Text(
                          '$_jumlahBintang',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: _navy,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const Text(
                'Huruf sambung: 10 level, 1 soal tiap level',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 16),

              for (final g in _groups) ...[
                _GroupSection(
                  group: g,
                  levelTerbuka: _levelTerbuka,
                  onLevelTap: _onLevelTap,
                ),
                const SizedBox(height: 18),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizGroup {
  final String label;
  final String caption;
  final Color color;
  final List<int> levels;

  const _QuizGroup({
    required this.label,
    required this.caption,
    required this.color,
    required this.levels,
  });
}

class _GroupSection extends StatelessWidget {
  final _QuizGroup group;
  final int levelTerbuka;
  final ValueChanged<int> onLevelTap;

  const _GroupSection({
    required this.group,
    required this.levelTerbuka,
    required this.onLevelTap,
  });

  static const Color _navy = Color(0xFF2A1B6B);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: group.color,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            group.label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          group.caption,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _navy,
          ),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            for (int i = 0; i < group.levels.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _LevelCard(
                  level: group.levels[i],
                  color: group.color,
                  terbuka: group.levels[i] <= levelTerbuka,
                  onTap: () => onLevelTap(group.levels[i]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _LevelCard extends StatelessWidget {
  final int level;
  final Color color;
  final bool terbuka;
  final VoidCallback onTap;

  const _LevelCard({
    required this.level,
    required this.color,
    required this.terbuka,
    required this.onTap,
  });

  static const Color _navy = Color(0xFF2A1B6B);
  static const Color _lockIcon = Color(0xFF9AA0A6);

  @override
  Widget build(BuildContext context) {
    final bg = terbuka ? color : Colors.white;
    final textColor = terbuka ? Colors.white : _navy;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          height: 70,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Level',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
              Text(
                '$level',
                style: TextStyle(
                  fontSize: 24,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),
              if (!terbuka)
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.lock_rounded, size: 11, color: _lockIcon),
                ),
            ],
          ),
        ),
      ),
    );
  }
}