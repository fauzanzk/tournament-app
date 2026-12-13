import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/entities/bracket_match.dart';

abstract class MatchRemoteDataSource {
  Future<List<BracketMatch>> fetchMatches(String tournamentId);
  Future<void> insertMatch(BracketMatch match);
  Future<void> editMatch(BracketMatch match);
  Future<void> removeMatch(String matchId);
}

class MatchRemoteDataSourceImpl implements MatchRemoteDataSource {
  final http.Client client;
  final String baseUrl;

  MatchRemoteDataSourceImpl({
    http.Client? client,
    this.baseUrl = 'http://localhost:3000/api',
  }) : client = client ?? http.Client();

  @override
  Future<List<BracketMatch>> fetchMatches(String tournamentId) async {
    final uri = Uri.parse('$baseUrl/matches')
        .replace(queryParameters: {'tournamentId': tournamentId});
    final response = await client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat pertandingan (${response.statusCode})');
    }
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => BracketMatch.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> insertMatch(BracketMatch match) async {
    final response = await client.post(
      Uri.parse('$baseUrl/matches'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(match.toJson()),
    );
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Gagal menambah pertandingan (${response.statusCode})');
    }
  }

  @override
  Future<void> editMatch(BracketMatch match) async {
    final response = await client.put(
      Uri.parse('$baseUrl/matches/${match.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(match.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal mengubah pertandingan (${response.statusCode})');
    }
  }

  @override
  Future<void> removeMatch(String matchId) async {
    final response = await client.delete(
      Uri.parse('$baseUrl/matches/$matchId'),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus pertandingan (${response.statusCode})');
    }
  }
}
