import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/produk.dart';

class ApiService {
  // Ganti dengan alamat API Anda (tanpa garis miring di akhir)
  static const String baseUrl = 'http://192.168.1.90/api';
  static const Duration _timeout = Duration(seconds: 15);
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  // ---------- READ ----------
  Future<List<Produk>> getProduk() async {
    final body = await _send(() => http.get(Uri.parse('$baseUrl/read.php')));
    final List data = body['data'] as List;
    return data.map((e) => Produk.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ---------- CREATE ----------
  Future<void> createProduk(Produk p) async {
    await _send(
      () => http.post(
        Uri.parse('$baseUrl/create.php'),
        headers: _headers,
        body: jsonEncode(p.toJson()),
      ),
    );
  }

  // ---------- UPDATE ----------
  Future<void> updateProduk(Produk p) async {
    if (p.id == null) throw ApiException('Produk belum memiliki id');
    await _send(
      () => http.put(
        Uri.parse('$baseUrl/update.php'),
        headers: _headers,
        body: jsonEncode({'id': int.parse(p.id!), ...p.toJson()}),
      ),
    );
  }

  // ---------- DELETE ----------
  Future<void> deleteProduk(String id) async {
    await _send(() => http.delete(Uri.parse('$baseUrl/delete.php?id=$id')));
  }

  // ---------- Inti: kirim request & tangani error ----------
  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    final http.Response res;
    try {
      res = await request().timeout(_timeout);
    } on TimeoutException {
      throw ApiException('Server tidak merespons, coba lagi');
    } catch (_) {
      // SocketException (Android/iOS) maupun ClientException (Web) masuk ke sini
      throw ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    }
    Map<String, dynamic> body;
    try {
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      // Biasanya terjadi jika server mengirim halaman HTML error, bukan JSON
      throw ApiException('Respons server tidak valid (HTTP ${res.statusCode})');
    }
    final ok = res.statusCode >= 200 && res.statusCode < 300;
    if (ok && body['success'] == true) return body;
    throw ApiException(
      body['message']?.toString() ?? 'Error HTTP ${res.statusCode}',
    );
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}
