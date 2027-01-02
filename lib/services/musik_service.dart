import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengamat rute, supaya musik berhenti saat layar lain menutupi dashboard.
/// Daftarkan di MaterialApp: navigatorObservers: [routeObserver]
final RouteObserver<PageRoute<dynamic>> routeObserver =
    RouteObserver<PageRoute<dynamic>>();

/// Musik latar dashboard. Bunyi hanya jika SEMUA ini benar:
///  1. saklar "Musik" di Profil menyala,
///  2. dashboard sedang tampil (tidak tertutup layar lain),
///  3. aplikasi sedang di depan (tidak di latar belakang).
class MusikService with WidgetsBindingObserver {
  MusikService._();
  static final MusikService instance = MusikService._();

  static const String _kunciPrefs = 'musik_aktif';
  static const String _berkas = 'audio/ui/dashboard.mp3'; // di assets/audio/ui/
  static const double _volume = 0.35;

  final AudioPlayer _player = AudioPlayer();

  /// Status saklar Musik (disimpan, jadi tetap setelah aplikasi ditutup).
  final ValueNotifier<bool> aktif = ValueNotifier<bool>(true);

  Future<void>? _muatFuture;
  Future<void> _antrian = Future.value();
  bool _berandaTampil = false;
  bool _appDiLatar = false;
  bool _sudahMulai = false;
  bool _sedangMain = false;

  bool get _harusMain => aktif.value && _berandaTampil && !_appDiLatar;

  /// Memuat pengaturan. Aman dipanggil berkali-kali.
  Future<void> muat() => _muatFuture ??= _muat();

  Future<void> _muat() async {
    final prefs = await SharedPreferences.getInstance();
    aktif.value = prefs.getBool(_kunciPrefs) ?? true;
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(_volume);
    } catch (e) {
      debugPrint('MusikService setup: $e');
    }
    WidgetsBinding.instance.addObserver(this);
  }

  /// Dipanggil saklar Musik di layar Profil.
  Future<void> aturAktif(bool nilai) async {
    await muat();
    aktif.value = nilai;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kunciPrefs, nilai);
    await _sinkron();
  }

  /// Dipanggil saat dashboard tampil / tertutup.
  Future<void> setBerandaTampil(bool tampil) async {
    await muat();
    _berandaTampil = tampil;
    await _sinkron();
  }

  /// Mencoba memulai lagi bila seharusnya bunyi tapi belum (mis. di browser,
  /// suara baru boleh jalan setelah pengguna mengetuk layar).
  void coba() {
    if (_harusMain && !_sedangMain) _sinkron();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appDiLatar = state != AppLifecycleState.resumed;
    _sinkron();
  }

  // Semua perubahan diproses satu per satu supaya tidak saling tabrakan.
  Future<void> _sinkron() {
    _antrian = _antrian.then((_) => _kerja());
    return _antrian;
  }

  Future<void> _kerja() async {
    try {
      if (_harusMain) {
        if (_sedangMain) return;
        if (_sudahMulai) {
          await _player.resume();
        } else {
          await _player.play(AssetSource(_berkas));
          _sudahMulai = true;
        }
        _sedangMain = true;
      } else {
        if (!_sedangMain) return;
        await _player.pause();
        _sedangMain = false;
      }
    } catch (e) {
      debugPrint('MusikService: $e');
      _sedangMain = false; // akan dicoba lagi pada panggilan berikutnya
    }
  }
}

/// Bungkus layar dashboard dengan widget ini. Musik bunyi selama dashboard
/// tampil, dan berhenti saat layar lain (Iqro, Kuis, Edit profil, dst.)
/// dibuka di atasnya atau saat pengguna keluar.
class MusikBeranda extends StatefulWidget {
  final Widget child;
  const MusikBeranda({super.key, required this.child});

  @override
  State<MusikBeranda> createState() => _MusikBerandaState();
}

class _MusikBerandaState extends State<MusikBeranda> with RouteAware {
  bool _terdaftar = false;

  @override
  void initState() {
    super.initState();
    MusikService.instance.setBerandaTampil(true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (!_terdaftar && route is PageRoute) {
      routeObserver.subscribe(this, route);
      _terdaftar = true;
    }
  }

  @override
  void didPushNext() => MusikService.instance.setBerandaTampil(false);

  @override
  void didPopNext() => MusikService.instance.setBerandaTampil(true);

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    MusikService.instance.setBerandaTampil(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => MusikService.instance.coba(),
      child: widget.child,
    );
  }
}