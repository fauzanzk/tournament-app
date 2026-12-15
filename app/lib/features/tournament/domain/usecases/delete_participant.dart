import '../repositories/participant_repository.dart';

class DeleteParticipant {
  final ParticipantRepository repository;

  const DeleteParticipant(this.repository);

  Future<void> call({
    required String tournamentId,
    required String participantId,
  }) {
    return repository.deleteParticipant(
      tournamentId: tournamentId,
      participantId: participantId,
    );
  }
}
