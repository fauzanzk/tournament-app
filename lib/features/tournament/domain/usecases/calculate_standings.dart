import '../entities/bracket_match.dart';

class CalculateStandings {
  Map<String, int> call(List<BracketMatch> matches) {
    final points = <String, int>{};

    void ensureParticipant(String name) {
      points.putIfAbsent(name, () => 0);
    }

    for (final match in matches) {
      ensureParticipant(match.playerA);
      ensureParticipant(match.playerB);

      if (!match.isFinished) continue;

      if (match.scoreA > match.scoreB) {
        points[match.playerA] = (points[match.playerA] ?? 0) + 3;
      } else if (match.scoreB > match.scoreA) {
        points[match.playerB] = (points[match.playerB] ?? 0) + 3;
      } else {
        points[match.playerA] = (points[match.playerA] ?? 0) + 1;
        points[match.playerB] = (points[match.playerB] ?? 0) + 1;
      }
    }

    final sortedEntries = points.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return {for (final entry in sortedEntries) entry.key: entry.value};
  }
}
