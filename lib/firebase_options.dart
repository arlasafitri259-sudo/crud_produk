class Produk {
  final String? id; // null jika produk belum disimpan
  final String nama;
  final int harga;
  final int stok;
  final String deskripsi;
  const Produk({
    this.id,
    required this.nama,
    required this.harga,
    required this.stok,
    this.deskripsi = '',
  });

  /// Dari JSON REST API. MySQL kadang mengirim angka sebagai string ("85000"),
  /// jadi semua angka dibaca lewat _toInt agar aman.
  factory Produk.fromJson(Map<String, dynamic> json) {
    return Produk(
      id: json['id']?.toString(),
      nama: json['nama'] ?? '',
      harga: _toInt(json['harga']),
      stok: _toInt(json['stok']),
      deskripsi: json['deskripsi'] ?? '',
    );
  }

  /// Dari dokumen Firestore (id dokumen terpisah dari isinya).
  factory Produk.fromFirestore(String docId, Map<String, dynamic> data) {
    return Produk(
      id: docId,
      nama: data['nama'] ?? '',
      harga: _toInt(data['harga']),
      stok: _toInt(data['stok']),
      deskripsi: data['deskripsi'] ?? '',
    );
  }

  /// Data yang dikirim ke server (tanpa id).
  Map<String, dynamic> toJson() => {
    'nama': nama,
    'harga': harga,
    'stok': stok,
    'deskripsi': deskripsi,
  };
  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }
}
