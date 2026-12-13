import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/tournament_model.dart';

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
    this.baseUrl = 'http://localhost:3000/api',
  }) : client = client ?? http.Client();

  @override
  Future<List<TournamentModel>> fetchTournaments() async {
    final response = await client.get(Uri.parse('$baseUrl/tournaments'));
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat turnamen (${response.statusCode})');
    }
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => TournamentModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> insertTournament(TournamentModel tournament) async {
    final response = await client.post(
      Uri.parse('$baseUrl/tournaments'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(tournament.toJson()),
    );
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Gagal menambah turnamen (${response.statusCode})');
    }
  }

  @override
  Future<void> updateTournament(TournamentModel tournament) async {
    final response = await client.put(
      Uri.parse('$baseUrl/tournaments/${tournament.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(tournament.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal memperbarui turnamen (${response.statusCode})');
    }
  }

  @override
  Future<void> deleteTournament(String id) async {
    final response = await client.delete(Uri.parse('$baseUrl/tournaments/$id'));
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus turnamen (${response.statusCode})');
    }
  }
}
