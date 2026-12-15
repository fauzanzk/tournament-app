import '../entities/tournament.dart';
import '../repositories/tournament_repository.dart';

class AddTournament {
  final TournamentRepository repository;

  AddTournament(this.repository);

  Future<void> call(Tournament tournament) =>
      repository.addTournament(tournament);
}
