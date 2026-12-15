import '../entities/participant.dart';
import '../repositories/participant_repository.dart';

class AddParticipants {
  final ParticipantRepository repository;

  const AddParticipants(this.repository);

  Future<List<Participant>> call({
    required String tournamentId,
    required List<String> names,
  }) {
    return repository.addParticipants(tournamentId: tournamentId, names: names);
  }
}
