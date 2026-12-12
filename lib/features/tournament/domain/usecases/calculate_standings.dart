import '../entities/bracket_match.dart';

class StandingEntry {
  final String player;
  final int points;
  final int wins;
  final int scoreDiff;

  const StandingEntry({
    required this.player,
    required this.points,
    required this.wins,
    required this.scoreDiff,
  });
}

class CalculateStandings {
  List<StandingEntry> call(List<BracketMatch> matches) {
    final points = <String, int>{};
    final wins = <String, int>{};
    final scoreDiff = <String, int>{};

    void ensureParticipant(String name) {
      points.putIfAbsent(name, () => 0);
      wins.putIfAbsent(name, () => 0);
      scoreDiff.putIfAbsent(name, () => 0);
    }

    for (final match in matches) {
      ensureParticipant(match.playerA);
      ensureParticipant(match.playerB);

      if (!match.isFinished) continue;

      scoreDiff[match.playerA] =
          (scoreDiff[match.playerA] ?? 0) + (match.scoreA - match.scoreB);
      scoreDiff[match.playerB] =
          (scoreDiff[match.playerB] ?? 0) + (match.scoreB - match.scoreA);

      if (match.scoreA > match.scoreB) {
        points[match.playerA] = (points[match.playerA] ?? 0) + 3;
        wins[match.playerA] = (wins[match.playerA] ?? 0) + 1;
      } else if (match.scoreB > match.scoreA) {
        points[match.playerB] = (points[match.playerB] ?? 0) + 3;
        wins[match.playerB] = (wins[match.playerB] ?? 0) + 1;
      } else {
        points[match.playerA] = (points[match.playerA] ?? 0) + 1;
        points[match.playerB] = (points[match.playerB] ?? 0) + 1;
      }
    }

    final entries = points.keys.map((player) {
      return StandingEntry(
        player: player,
        points: points[player] ?? 0,
        wins: wins[player] ?? 0,
        scoreDiff: scoreDiff[player] ?? 0,
      );
    }).toList();

    // Urutkan: Poin tertinggi -> Jumlah menang -> Selisih skor
    entries.sort((a, b) {
      final byPoints = b.points.compareTo(a.points);
      if (byPoints != 0) return byPoints;

      final byWins = b.wins.compareTo(a.wins);
      if (byWins != 0) return byWins;

      return b.scoreDiff.compareTo(a.scoreDiff);
    });

    return entries;
  }
}
