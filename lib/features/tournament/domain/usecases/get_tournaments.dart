import '../entities/tournament.dart';
import '../repositories/tournament_repository.dart';

class GetTournaments {
  final TournamentRepository repository;

  const GetTournaments(this.repository);

  Future<List<Tournament>> call({
    String? query,
    String? category,
    bool onlyLive = false,
  }) {
    return repository.getTournaments(
      query: query,
      category: category,
      onlyLive: onlyLive,
    );
  }
}
