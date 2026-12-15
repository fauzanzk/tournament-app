import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../domain/entities/bracket_match.dart';

const String kApiBaseUrl = 'http://localhost:3000/api';
const Duration kApiTimeout = Duration(seconds: 8);

abstract class MatchRemoteDataSource {
  Future<List<BracketMatch>> fetchMatches(String tournamentId);
  Future<void> insertMatch(BracketMatch match);
  Future<void> editMatch(BracketMatch match);
  Future<void> removeMatch(String matchId);
}

class MatchRemoteDataSourceImpl implements MatchRemoteDataSource {
  final http.Client client;
  final String baseUrl;

  MatchRemoteDataSourceImpl({http.Client? client, this.baseUrl = kApiBaseUrl})
    : client = client ?? http.Client();

  String _extractErrorMessage(http.Response response, String fallback) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['message'] != null) {
        return '${decoded['message']} (${response.statusCode})';
      }
    } catch (_) {}
    return '$fallback (${response.statusCode})';
  }

  Future<http.Response> _send(
    Future<http.Response> Function() request,
    String actionLabel,
  ) async {
    try {
      return await request().timeout(kApiTimeout);
    } on TimeoutException {
      throw Exception('Koneksi timeout saat $actionLabel. Coba lagi.');
    } on SocketException {
      throw Exception(
        'Tidak dapat terhubung ke server API ($baseUrl) saat$actionLabel.',
      );
    } on http.ClientException catch (e) {
      throw Exception('Kesalahan jaringan saat $actionLabel:${e.message}');
    }
  }

  @override
  Future<List<BracketMatch>> fetchMatches(String tournamentId) async {
    final uri = Uri.parse('$baseUrl/matches')
        .replace(queryParameters: {'tournamentId': tournamentId});
    final response = await _send(() => client.get(uri), 'memuat pertandingan');

    if (response.statusCode != 200) {
      throw Exception(
        _extractErrorMessage(response, 'Gagal memuat pertandingan'),
      );
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => BracketMatch.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> insertMatch(BracketMatch match) async {
    final response = await _send(
      () => client.post(
        Uri.parse('$baseUrl/matches'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(match.toJson()),
      ),
      'menambah pertandingan',
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception(
        _extractErrorMessage(response, 'Gagal menambah pertandingan'),
      );
    }
  }

  @override
  Future<void> editMatch(BracketMatch match) async {
    final response = await _send(
      () => client.put(
        Uri.parse('$baseUrl/matches/${match.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(match.toJson()),
      ),
      'memperbarui pertandingan',
    );

    if (response.statusCode != 200) {
      throw Exception(
        _extractErrorMessage(response, 'Gagal memperbarui pertandingan'),
      );
    }
  }

  @override
  Future<void> removeMatch(String matchId) async {
    final response = await _send(
      () => client.delete(Uri.parse('$baseUrl/matches/$matchId')),
      'menghapus pertandingan',
    );

    if (response.statusCode != 200) {
      throw Exception(
        _extractErrorMessage(response, 'Gagal menghapus pertandingan'),
      );
    }
  }
}
