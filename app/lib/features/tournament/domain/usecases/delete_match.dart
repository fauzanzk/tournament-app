import '../repositories/match_repository.dart';

class DeleteMatch {
  final MatchRepository repository;

  DeleteMatch(this.repository);

  Future<void> call(String matchId) {
    return repository.deleteMatch(matchId);
  }
}
