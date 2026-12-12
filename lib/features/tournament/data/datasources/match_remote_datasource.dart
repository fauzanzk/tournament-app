import '../../domain/entities/bracket_match.dart';

abstract class MatchRemoteDataSource {
  Future<List<BracketMatch>> fetchMatches(String tournamentId);
  Future<void> insertMatch(BracketMatch match);
  Future<void> editMatch(BracketMatch match);
  Future<void> removeMatch(String matchId);
}

class MatchRemoteDataSourceImpl implements MatchRemoteDataSource {
  final List<BracketMatch> _matches = [];

  @override
  Future<List<BracketMatch>> fetchMatches(String tournamentId) async {
    return _matches
        .where((match) => match.tournamentId == tournamentId)
        .toList();
  }

  @override
  Future<void> insertMatch(BracketMatch match) async {
    _matches.add(match);
  }

  @override
  Future<void> editMatch(BracketMatch match) async {
    final index = _matches.indexWhere((item) => item.id == match.id);
    if (index != -1) {
      _matches[index] = match;
    }
  }

  @override
  Future<void> removeMatch(String matchId) async {
    _matches.removeWhere((item) => item.id == matchId);
  }
}
