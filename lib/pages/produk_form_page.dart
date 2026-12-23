import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/produk.dart';
import '../utils/format.dart';

// ==========================================
// FORM TAMBAH DAN EDIT PRODUK
// ==========================================

class ProdukFormPage extends StatefulWidget {
  final Produk? produk;
  final Future<void> Function(Produk produk) onSave;

  const ProdukFormPage({super.key, this.produk, required this.onSave});

  @override
  State<ProdukFormPage> createState() => _ProdukFormPageState();
}

class _ProdukFormPageState extends State<ProdukFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nama;
  late final TextEditingController _harga;
  late final TextEditingController _stok;
  late final TextEditingController _deskripsi;

  bool _menyimpan = false;

  bool get _modeEdit => widget.produk != null;

  @override
  void initState() {
    super.initState();

    final p = widget.produk;

    _nama = TextEditingController(text: p?.nama ?? '');
    _harga = TextEditingController(text: p == null ? '' : '${p.harga}');
    _stok = TextEditingController(text: p == null ? '' : '${p.stok}');
    _deskripsi = TextEditingController(text: p?.deskripsi ?? '');
  }

  @override
  void dispose() {
    _nama.dispose();
    _harga.dispose();
    _stok.dispose();
    _deskripsi.dispose();

    super.dispose();
  }

  // Validasi angka
  String? _wajibAngka(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Wajib diisi';
    }

    final n = int.tryParse(v);

    if (n == null) {
      return 'Harus berupa angka';
    }

    if (n > 2000000000) {
      return 'Maksimal 2.000.000.000';
    }

    return null;
  }

  // Dekorasi input
  InputDecoration _dekor(String label, {String? prefix}) {
    return InputDecoration(
      labelText: label,
      prefixText: prefix,
      border: const OutlineInputBorder(),
    );
  }

  // Menyimpan produk
  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _menyimpan = true;
    });

    final produk = Produk(
      id: widget.produk?.id,
      nama: _nama.text.trim(),
      harga: int.parse(_harga.text),
      stok: int.parse(_stok.text),
      deskripsi: _deskripsi.text.trim(),
    );

    try {
      await widget.onSave(produk);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _menyimpan = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_modeEdit ? 'Edit Produk' : 'Tambah Produk')),

      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Nama produk
            TextFormField(
              controller: _nama,
              maxLength: 100,
              textCapitalization: TextCapitalization.words,
              decoration: _dekor('Nama produk'),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Wajib diisi';
                }
                return null;
              },
            ),

            const SizedBox(height: 12),

            // Harga produk
            TextFormField(
              controller: _harga,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: _dekor('Harga', prefix: 'Rp '),
              validator: _wajibAngka,
            ),

            const SizedBox(height: 12),

            // Stok produk
            TextFormField(
              controller: _stok,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: _dekor('Stok'),
              validator: _wajibAngka,
            ),

            const SizedBox(height: 12),

            // Deskripsi produk
            TextFormField(
              controller: _deskripsi,
              maxLines: 3,
              decoration: _dekor('Deskripsi (opsional)'),
            ),

            const SizedBox(height: 20),

            // Tombol simpan
            FilledButton.icon(
              onPressed: _menyimpan ? null : _simpan,
              icon: _menyimpan
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// KARTU PRODUK
// ==========================================

class ProdukCard extends StatelessWidget {
  final Produk produk;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ProdukCard({
    super.key,
    required this.produk,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final habis = produk.stok == 0;

    return Card(
      child: ListTile(
        onTap: onTap,

        leading: CircleAvatar(
          child: Text(produk.nama.isEmpty ? '?' : produk.nama[0].toUpperCase()),
        ),

        title: Text(
          produk.nama,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),

        subtitle: Text(
          '${formatRupiah(produk.harga)} • Stok: ${produk.stok}'
          '${produk.deskripsi.isEmpty ? '' : '\n${produk.deskripsi}'}',
          style: TextStyle(color: habis ? Colors.red : null),
        ),

        isThreeLine: produk.deskripsi.isNotEmpty,

        trailing: IconButton(
          tooltip: 'Hapus',
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: onDelete,
        ),
      ),
    );
  }
}

// ==========================================
// PESAN DATA KOSONG
// ==========================================

class PesanKosong extends StatelessWidget {
  const PesanKosong({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 200),
        Center(child: Text('Belum ada produk. Tekan Tambah.')),
      ],
    );
  }
}

// ==========================================
// PESAN ERROR
// ==========================================

class PesanError extends StatelessWidget {
  final String pesan;
  final VoidCallback onRetry;

  const PesanError({super.key, required this.pesan, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off, size: 56, color: Colors.grey),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(pesan, textAlign: TextAlign.center),
          ),

          FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
        ],
      ),
    );
  }
}

// ==========================================
// DIALOG KONFIRMASI HAPUS
// ==========================================

Future<bool> konfirmasiHapus(BuildContext context, String nama) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: const Text('Hapus produk?'),

        content: Text('"$nama" akan dihapus permanen.'),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx, false);
            },
            child: const Text('Batal'),
          ),

          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx, true);
            },
            child: const Text('Hapus'),
          ),
        ],
      );
    },
  );

  return hasil ?? false;
}
