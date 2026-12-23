
import 'package:flutter/material.dart';

import '../models/produk.dart';
import '../services/api_service.dart';
import 'produk_form_page.dart';

class RestListPage extends StatefulWidget {
  const RestListPage({super.key});

  @override
  State<RestListPage> createState() => _RestListPageState();
}

class _RestListPageState extends State<RestListPage> {
  final ApiService _api = ApiService();

  late Future<List<Produk>> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.getProduk();
  }

  // Memuat ulang daftar produk
  Future<void> _reload() async {
    final f = _api.getProduk();

    if (!mounted) return;

    setState(() {
      _future = f;
    });

    try {
      await f;
    } catch (_) {
      // Error ditampilkan melalui FutureBuilder
    }
  }

  // Menampilkan pesan
  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  // CREATE dan UPDATE
  Future<void> _bukaForm([Produk? produk]) async {
    final tersimpan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProdukFormPage(
          produk: produk,
          onSave: (p) {
            return p.id == null
                ? _api.createProduk(p)
                : _api.updateProduk(p);
          },
        ),
      ),
    );

    if (!mounted || tersimpan != true) return;

    _snack(
      produk == null
          ? 'Produk berhasil ditambahkan'
          : 'Produk berhasil diperbarui',
    );

    await _reload();
  }

  // DELETE
  Future<void> _hapus(Produk p) async {
    final yakin = await konfirmasiHapus(context, p.nama);

    if (!yakin) return;

    if (p.id == null) {
      _snack('ID produk tidak ditemukan');
      return;
    }

    try {
      await _api.deleteProduk(p.id!);

      if (!mounted) return;

      _snack('${p.nama} berhasil dihapus');

      await _reload();
    } catch (e) {
      if (!mounted) return;

      _snack('Gagal menghapus produk: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Produk (REST API)'),
      ),

      // Tombol tambah produk
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),

      // Daftar produk
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<Produk>>(
          future: _future,
          builder: (context, snap) {
            // Kondisi loading
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // Kondisi error
            if (snap.hasError) {
              return PesanError(
                pesan: snap.error.toString(),
                onRetry: _reload,
              );
            }

            // Mengambil data produk
            final List<Produk> list = snap.data ?? [];

            // Kondisi data kosong
            if (list.isEmpty) {
              return const PesanKosong();
            }

            // Menampilkan daftar produk
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
              itemCount: list.length,
              itemBuilder: (context, i) {
                return ProdukCard(
                  produk: list[i],
                  onTap: () => _bukaForm(list[i]),
                  onDelete: () => _hapus(list[i]),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
