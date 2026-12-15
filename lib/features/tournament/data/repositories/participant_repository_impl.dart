import '../../domain/entities/participant.dart';
import '../../domain/repositories/participant_repository.dart';
import '../datasources/participant_remote_datasource.dart';

class ParticipantRepositoryImpl implements ParticipantRepository {
  final ParticipantRemoteDataSource remoteDataSource;

  const ParticipantRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Participant>> getParticipants(String tournamentId) {
    return remoteDataSource.fetchParticipants(tournamentId);
  }

  @override
  Future<List<Participant>> addParticipants({
    required String tournamentId,
    required List<String> names,
  }) {
    return remoteDataSource.insertParticipants(
      tournamentId: tournamentId,
      names: names,
    );
  }

  @override
  Future<void> deleteParticipant({
    required String tournamentId,
    required String participantId,
  }) {
    return remoteDataSource.removeParticipant(
      tournamentId: tournamentId,
      participantId: participantId,
    );
  }
}
