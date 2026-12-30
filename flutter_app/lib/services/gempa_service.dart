import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../models/gempa.dart';
import 'api_service.dart' show ApiException;

class GempaService {
  GempaService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static final endpoint = Uri.https(
    'use.apiindonesia.id',
    '/api/v1/gempa/terkini',
  );

  Future<List<Gempa>> fetch(String? apiKey) async {
    try {
      final body = apiKey == null
          ? await rootBundle.loadString('assets/gempa_contoh.json')
          : await _request(apiKey);
      final json = jsonDecode(body);
      if (json is! Map || json['data'] is! List) throw const FormatException();
      return [
        for (final item in json['data'])
          if (item is Map<String, dynamic>)
            Gempa.fromJson(item)
          else
            throw const FormatException(),
      ];
    } on FormatException {
      throw const ApiException('Format data gempa tidak sesuai.');
    } on TimeoutException {
      throw const ApiException(
        'Waktu tunggu habis. Periksa koneksi lalu coba lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Tidak bisa menghubungi API Indonesia. Periksa koneksi internet.',
      );
    }
  }

  Future<String> _request(String apiKey) async {
    if (!RegExp(r'^[!-~]+$').hasMatch(apiKey)) {
      throw const ApiException('Periksa kembali API key.');
    }
    final response = await _client
        .get(
          endpoint,
          headers: {'Accept': 'application/json', 'x-api-key': apiKey},
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) return utf8.decode(response.bodyBytes);
    final message = switch (response.statusCode) {
      401 || 403 => 'Akses ditolak. Periksa API key dan izin akses Gempa.',
      402 => 'Kredit API Indonesia tidak mencukupi.',
      429 => 'Batas permintaan tercapai. Coba lagi nanti.',
      _ => 'API Indonesia tidak dapat memuat data gempa.',
    };
    throw ApiException(message, statusCode: response.statusCode);
  }

  void dispose() => _client.close();
}
