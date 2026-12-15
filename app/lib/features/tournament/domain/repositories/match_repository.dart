import '../entities/bracket_match.dart';

abstract class MatchRepository {
  Future<List<BracketMatch>> getMatchesByTournament(String tournamentId);
  Future<void> addMatch(BracketMatch match);
  Future<void> updateMatch(BracketMatch match);
  Future<void> deleteMatch(String matchId);
}
