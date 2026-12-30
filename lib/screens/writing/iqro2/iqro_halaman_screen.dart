/// Kotak peringatan di tengah beberapa baris.
class IqroKotakTengah {
  final int dariBaris;
  final int sampaiBaris;
  final String teks;
  final String teksTebal;

  const IqroKotakTengah({
    required this.dariBaris,
    required this.sampaiBaris,
    required this.teks,
    this.teksTebal = '',
  });
}

/// Isi satu halaman Iqro.
class IqroHalaman {
  final String instruksi;
  final List<String> legend;
  final List<List<String>> baris;
  final bool adaJudul;
  final bool tampilkanGaris;
  final Set<int> barisTanpaPembagi;
  final int? hurufPerBalok;
  final Set<int> barisGarisPutus;
  final String catatan;

  /// Per baris: nomor sel (mulai dari 0) yang isinya teks Latin.
  final Map<int, Set<int>> selLatin;

  /// Ukuran font khusus per baris. Contoh: {0: 30}.
  final Map<int, double> ukuranFontBaris;

  /// Teks yang tampil di paling bawah kartu.
  final String instruksiBawah;

  /// Kotak peringatan di tengah beberapa baris. Null = tidak ada.
  final IqroKotakTengah? kotakTengah;

  /// Opsional: nomor baris pada nama file audio untuk tiap baris di [baris].
  /// Contoh: [0, 0, 1, 2] = baris 0 dan 1 memakai b0, baris 2 memakai b1.
  /// Kalau null, nomor dihitung otomatis.
  final List<int>? nomorBarisAudio;

  /// Opsional: tambahan nomor balok per baris, untuk baris yang berbagi
  /// satu nomor audio. Contoh: [0, 2, 0] = baris 1 memakai k3, k4.
  final List<int>? offsetBalokAudio;

  const IqroHalaman({
    required this.instruksi,
    required this.legend,
    required this.baris,
    this.adaJudul = false,
    this.tampilkanGaris = true,
    this.barisTanpaPembagi = const {},
    this.hurufPerBalok,
    this.barisGarisPutus = const {},
    this.catatan = '',
    this.selLatin = const {},
    this.ukuranFontBaris = const {},
    this.instruksiBawah = '',
    this.kotakTengah,
    this.nomorBarisAudio,
    this.offsetBalokAudio,
  });
}