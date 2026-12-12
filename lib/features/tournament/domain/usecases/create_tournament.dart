import '../entities/tournament.dart';
import '../repositories/tournament_repository.dart';

class CreateTournament {
  final TournamentRepository repository;

  const CreateTournament(this.repository);

  Future<void> call(Tournament tournament) {
    return repository.addTournament(tournament);
  }
}
