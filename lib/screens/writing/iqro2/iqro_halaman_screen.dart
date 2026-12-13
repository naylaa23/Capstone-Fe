/// Kotak peringatan di tengah beberapa baris.
/// Contoh: "Keliru Baca Panjang - Pendek Adalah KESALAHAN BESAR !!"
class IqroKotakTengah {
  /// Index baris awal (mulai dari 0).
  final int dariBaris;

  /// Index baris akhir (termasuk).
  final int sampaiBaris;

  /// Teks biasa di dalam kotak.
  final String teks;

  /// Teks tebal di bagian bawah kotak (opsional).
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
  /// Tampil di paling atas kartu.
  final String instruksi;

  /// Baris contoh di bawah instruksi.
  final List<String> legend;

  /// Urutan baca: dari kanan ke kiri.
  final List<List<String>> baris;

  /// true = baris pertama di [baris] adalah judul (tanpa garis tengah).
  final bool adaJudul;

  /// false = tidak ada garis antar huruf dan antar baris.
  final bool tampilkanGaris;

  /// Nomor baris (mulai dari 0, termasuk baris judul) yang tidak punya
  /// garis vertikal. Contoh: {6, 7} = dua baris terakhir tanpa garis.
  final Set<int> barisTanpaPembagi;

  /// Kalau diisi, garis vertikal muncul setiap N huruf.
  /// Contoh: 3 = satu baris 9 huruf dibagi jadi 3 balok berisi 3 huruf.
  /// Kalau kosong (null), garis hanya satu di tengah baris.
  final int? hurufPerBalok;

  /// Nomor baris (mulai dari 0) yang garis bawahnya berupa titik-titik,
  /// bukan garis lurus. Contoh: {0} = garis di bawah baris pertama putus-putus.
  final Set<int> barisGarisPutus;

  /// Teks catatan di bawah kotak bacaan (dengan garis pemisah di atasnya).
  /// Kalau kosong, tidak ditampilkan.
  final String catatan;

  /// Per baris: nomor sel (mulai dari 0) yang isinya teks Latin.
  /// Contoh: {0: {1}} = baris 0, sel ke-1 adalah teks Latin.
  final Map<int, Set<int>> selLatin;

  /// Ukuran font khusus per baris. Contoh: {0: 30}.
  final Map<int, double> ukuranFontBaris;

  /// Teks yang tampil di paling bawah kartu. Kosong = tidak ditampilkan.
  final String instruksiBawah;

  /// Kotak peringatan di tengah beberapa baris. Null = tidak ada.
  final IqroKotakTengah? kotakTengah;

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
  });
}