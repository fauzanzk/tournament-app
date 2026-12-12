import '../entities/tournament.dart';

abstract class TournamentRepository {
  Future<List<Tournament>> getTournaments({
    String? query,
    String? category,
    bool onlyLive = false,
  });

  Future<void> addTournament(Tournament tournament);
  Future<void> updateTournament(Tournament tournament);
  Future<void> deleteTournament(String id);
}
