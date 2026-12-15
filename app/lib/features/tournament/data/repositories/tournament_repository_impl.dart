import '../../domain/entities/tournament.dart';
import '../../domain/repositories/tournament_repository.dart';
import '../datasources/tournament_remote_datasource.dart';
import '../models/tournament_model.dart';

class TournamentRepositoryImpl implements TournamentRepository {
  final TournamentRemoteDataSource remoteDataSource;

  const TournamentRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Tournament>> getTournaments({
    String? query,
    String? category,
    bool onlyLive = false,
  }) async {
    final items = await remoteDataSource.fetchTournaments();

    return items.where((item) {
      final matchesQuery =
          query == null ||
          query.trim().isEmpty ||
          item.name.toLowerCase().contains(query.toLowerCase()) ||
          item.category.toLowerCase().contains(query.toLowerCase());

      final matchesCategory =
          category == null ||
          category.trim().isEmpty ||
          category == 'All' ||
          item.category.toLowerCase() == category.toLowerCase();

      final matchesLive = !onlyLive || item.isLive;

      return matchesQuery && matchesCategory && matchesLive;
    }).toList();
  }

  @override
  Future<void> addTournament(Tournament tournament) {
    return remoteDataSource.insertTournament(_toModel(tournament));
  }

  @override
  Future<void> updateTournament(Tournament tournament) {
    return remoteDataSource.updateTournament(_toModel(tournament));
  }

  @override
  Future<void> deleteTournament(String id) {
    return remoteDataSource.deleteTournament(id);
  }

  TournamentModel _toModel(Tournament tournament) {
    return TournamentModel(
      id: tournament.id,
      name: tournament.name,
      category: tournament.category,
      format: tournament.format,
      isLive: tournament.isLive,
      liveStreamUrl: tournament.liveStreamUrl,
      scheduleInfo: tournament.scheduleInfo,
      detailInfo: tournament.detailInfo,
    );
  }
}
