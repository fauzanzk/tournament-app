import '../entities/participant.dart';

abstract class ParticipantRepository {
  Future<List<Participant>> getParticipants(String tournamentId);

  Future<List<Participant>> addParticipants({
    required String tournamentId,
    required List<String> names,
  });

  Future<void> deleteParticipant({
    required String tournamentId,
    required String participantId,
  });
}
