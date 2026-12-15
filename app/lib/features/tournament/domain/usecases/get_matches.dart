import '../entities/bracket_match.dart';
import '../repositories/match_repository.dart';

class GetMatches {
  final MatchRepository repository;

  GetMatches(this.repository);

  Future<List<BracketMatch>> call(String tournamentId) {
    return repository.getMatchesByTournament(tournamentId);
  }
}
