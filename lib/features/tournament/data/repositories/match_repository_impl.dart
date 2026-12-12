import '../../domain/entities/bracket_match.dart';
import '../../domain/repositories/match_repository.dart';
import '../datasources/match_remote_datasource.dart';

class MatchRepositoryImpl implements MatchRepository {
  final MatchRemoteDataSource remoteDataSource;

  MatchRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<BracketMatch>> getMatchesByTournament(String tournamentId) {
    return remoteDataSource.fetchMatches(tournamentId);
  }

  @override
  Future<void> addMatch(BracketMatch match) {
    return remoteDataSource.insertMatch(match);
  }

  @override
  Future<void> updateMatch(BracketMatch match) {
    return remoteDataSource.editMatch(match);
  }

  @override
  Future<void> deleteMatch(String matchId) {
    return remoteDataSource.removeMatch(matchId);
  }
}
