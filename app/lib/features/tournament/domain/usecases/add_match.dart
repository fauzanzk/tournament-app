import '../entities/bracket_match.dart';
import '../repositories/match_repository.dart';

class AddMatch {
  final MatchRepository repository;

  AddMatch(this.repository);

  Future<void> call(BracketMatch match) {
    return repository.addMatch(match);
  }
}
