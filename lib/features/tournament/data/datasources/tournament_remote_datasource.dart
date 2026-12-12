import '../models/tournament_model.dart';

abstract class TournamentRemoteDataSource {
  Future<List<TournamentModel>> fetchTournaments();
  Future<void> insertTournament(TournamentModel tournament);
  Future<void> updateTournament(TournamentModel tournament);
  Future<void> deleteTournament(String id);
}

class TournamentRemoteDataSourceImpl implements TournamentRemoteDataSource {
  final List<TournamentModel> _items = [
    const TournamentModel(
      id: '1',
      name: 'Swiss Chess Open 2026',
      category: 'Catur',
      format: 'Swiss',
      isLive: true,
      liveStreamUrl: 'https://youtube.com/live/swiss-chess-open',
      scheduleInfo: 'Round 4: Hari ini 19:30 WIB\nRound 5: Besok 14:00 WIB',
      detailInfo: 'Sistem Swiss 7 ronde. Live update papan dan link streaming tersedia.',
    ),
    const TournamentModel(
      id: '2',
      name: 'Cup Futsal Antar Komunitas',
      category: 'Olahraga',
      format: 'Single Elimination',
      isLive: true,
      liveStreamUrl: 'https://twitch.tv/futsal-komunitas',
      scheduleInfo: 'Semifinal: Hari ini 20:15 WIB\nFinal: Hari ini 21:30 WIB',
      detailInfo: '16 tim sistem gugur. Lokasi: GOR Indoor.',
    ),
    const TournamentModel(
      id: '3',
      name: 'Valorant Campus Clash',
      category: 'Esports',
      format: 'Single Elimination',
      isLive: false,
      liveStreamUrl: null,
      scheduleInfo: 'Qualifier: Sabtu 13:00 WIB',
      detailInfo:
          'Pertandingan online BO3. Link live akan muncul saat match dimulai.',
    ),
  ];

  @override
  Future<List<TournamentModel>> fetchTournaments() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List<TournamentModel>.from(_items);
  }

  @override
  Future<void> insertTournament(TournamentModel tournament) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _items.insert(0, tournament);
  }

  @override
  Future<void> updateTournament(TournamentModel tournament) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final index = _items.indexWhere((item) => item.id == tournament.id);
    if (index != -1) {
      _items[index] = tournament;
    }
  }

  @override
  Future<void> deleteTournament(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _items.removeWhere((item) => item.id == id);
  }
}
