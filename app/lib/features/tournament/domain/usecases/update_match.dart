import '../entities/bracket_match.dart';
import '../repositories/match_repository.dart';

class UpdateMatch {
  final MatchRepository repository;

  UpdateMatch(this.repository);

  Future<void> call(BracketMatch match) {
    return repository.updateMatch(match);
  }
}
