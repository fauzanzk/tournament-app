import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/tournament_model.dart';
import 'match_remote_datasource.dart' show kApiBaseUrl, kApiTimeout;

abstract class TournamentRemoteDataSource {
  Future<List<TournamentModel>> fetchTournaments();
  Future<void> insertTournament(TournamentModel tournament);
  Future<void> updateTournament(TournamentModel tournament);
  Future<void> deleteTournament(String id);
}

class TournamentRemoteDataSourceImpl implements TournamentRemoteDataSource {
  final http.Client client;
  final String baseUrl;

  TournamentRemoteDataSourceImpl({
    http.Client? client,
    this.baseUrl = kApiBaseUrl,
  }) : client = client ?? http.Client();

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
        'Tidak dapat terhubung ke server API ($baseUrl) saat $actionLabel.',
      );
    } on http.ClientException catch (e) {
      throw Exception('Kesalahan jaringan saat $actionLabel: ${e.message}');
    }
  }

  @override
  Future<List<TournamentModel>> fetchTournaments() async {
    final response = await _send(
      () => client.get(Uri.parse('$baseUrl/tournaments')),
      'memuat turnamen',
    );

    if (response.statusCode != 200) {
      throw Exception(_extractErrorMessage(response, 'Gagal memuat turnamen'));
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => TournamentModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> insertTournament(TournamentModel tournament) async {
    final response = await _send(
      () => client.post(
        Uri.parse('$baseUrl/tournaments'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(tournament.toJson()),
      ),
      'menambah turnamen',
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception(
        _extractErrorMessage(response, 'Gagal menambah turnamen'),
      );
    }
  }

  @override
  Future<void> updateTournament(TournamentModel tournament) async {
    final response = await _send(
      () => client.put(
        Uri.parse('$baseUrl/tournaments/${tournament.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(tournament.toJson()),
      ),
      'memperbarui turnamen',
    );

    if (response.statusCode != 200) {
      throw Exception(
        _extractErrorMessage(response, 'Gagal memperbarui turnamen'),
      );
    }
  }

  @override
  Future<void> deleteTournament(String id) async {
    final response = await _send(
      () => client.delete(Uri.parse('$baseUrl/tournaments/$id')),
      'menghapus turnamen',
    );

    if (response.statusCode != 200) {
      throw Exception(
        _extractErrorMessage(response, 'Gagal menghapus turnamen'),
      );
    }
  }
}
