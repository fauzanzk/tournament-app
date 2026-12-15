import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/participant_model.dart';
import 'match_remote_datasource.dart' show kApiBaseUrl, kApiTimeout;

abstract class ParticipantRemoteDataSource {
  Future<List<ParticipantModel>> fetchParticipants(String tournamentId);

  Future<List<ParticipantModel>> insertParticipants({
    required String tournamentId,
    required List<String> names,
  });

  Future<void> removeParticipant({
    required String tournamentId,
    required String participantId,
  });
}

class ParticipantRemoteDataSourceImpl implements ParticipantRemoteDataSource {
  final http.Client client;
  final String baseUrl;

  ParticipantRemoteDataSourceImpl({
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

  List<ParticipantModel> _parseParticipantList(
    String body,
    String tournamentId,
  ) {
    final decoded = jsonDecode(body);
    final List<dynamic> rawList = decoded is List<dynamic>
        ? decoded
        : (decoded is Map<String, dynamic> && decoded['data'] is List<dynamic>)
        ? decoded['data'] as List<dynamic>
        : const [];

    return rawList
        .map(
          (item) => ParticipantModel.fromJson(
            item as Map<String, dynamic>,
            fallbackTournamentId: tournamentId,
          ),
        )
        .toList();
  }

  @override
  Future<List<ParticipantModel>> fetchParticipants(String tournamentId) async {
    final response = await _send(
      () => client.get(
        Uri.parse('$baseUrl/tournaments/$tournamentId/participants'),
      ),
      'memuat peserta',
    );

    if (response.statusCode != 200) {
      throw Exception(_extractErrorMessage(response, 'Gagal memuat peserta'));
    }

    return _parseParticipantList(response.body, tournamentId);
  }

  @override
  Future<List<ParticipantModel>> insertParticipants({
    required String tournamentId,
    required List<String> names,
  }) async {
    final response = await _send(
      () => client.post(
        Uri.parse('$baseUrl/tournaments/$tournamentId/participants'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'names': names}),
      ),
      'menambah peserta',
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(_extractErrorMessage(response, 'Gagal menambah peserta'));
    }

    // Jika backend mengembalikan daftar terbaru langsung, pakai itu;
    // jika hanya mengembalikan status/item baru, muat ulang agar sinkron.
    final decoded = jsonDecode(response.body);
    if (decoded is List<dynamic> ||
        (decoded is Map<String, dynamic> && decoded['data'] is List<dynamic>)) {
      return _parseParticipantList(response.body, tournamentId);
    }

    return fetchParticipants(tournamentId);
  }

  @override
  Future<void> removeParticipant({
    required String tournamentId,
    required String participantId,
  }) async {
    final response = await _send(
      () => client.delete(
        Uri.parse(
          '$baseUrl/tournaments/$tournamentId/participants/$participantId',
        ),
      ),
      'menghapus peserta',
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(
        _extractErrorMessage(response, 'Gagal menghapus peserta'),
      );
    }
  }
}
