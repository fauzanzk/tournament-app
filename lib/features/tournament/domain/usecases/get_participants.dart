import '../entities/participant.dart';
import '../repositories/participant_repository.dart';

class GetParticipants {
  final ParticipantRepository repository;

  const GetParticipants(this.repository);

  Future<List<Participant>> call(String tournamentId) {
    return repository.getParticipants(tournamentId);
  }
}
