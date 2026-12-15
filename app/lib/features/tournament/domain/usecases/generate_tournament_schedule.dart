import 'dart:math';

class GeneratedMatchDraft {
  final int roundNumber;
  final int matchOrder;
  final String playerA;
  final String playerB;
  final DateTime scheduledAt;
  final int court;

  const GeneratedMatchDraft({
    required this.roundNumber,
    required this.matchOrder,
    required this.playerA,
    required this.playerB,
    required this.scheduledAt,
    required this.court,
  });
}

class MatchHistoryRecord {
  final int roundNumber;
  final String playerA;
  final String playerB;
  final int scoreA;
  final int scoreB;
  final bool isFinished;

  const MatchHistoryRecord({
    this.roundNumber = 1,
    required this.playerA,
    required this.playerB,
    required this.scoreA,
    required this.scoreB,
    required this.isFinished,
  });
}

class GenerateTournamentSchedule {
  List<GeneratedMatchDraft> call({
    required List<String> participants,
    required String format,
    required DateTime startTime,
    int roundNumber = 1,
    int matchDurationMinutes = 30,
    int breakMinutes = 10,
    int courts = 1,
    int? seed,
    List<MatchHistoryRecord> previousMatches = const [],
  }) {
    final safeRound = roundNumber < 1 ? 1 : roundNumber;
    final isSwiss = format.toLowerCase().contains('swiss');
    final random = seed != null ? Random(seed) : Random.secure();

    final pairs = <(String, String)>[];

    if (isSwiss) {
      final cleaned = participants
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (cleaned.length < 2) return [];

      final points = <String, int>{for (final p in cleaned) p: 0};
      final byeCount = <String, int>{for (final p in cleaned) p: 0};
      final playedPairs = <String>{};

      String pairKey(String a, String b) {
        final sorted = [a, b]..sort();
        return '${sorted[0]}||${sorted[1]}';
      }

      for (final m in previousMatches) {
        if (m.playerB.trim().toUpperCase() == 'BYE') {
          if (byeCount.containsKey(m.playerA)) {
            byeCount[m.playerA] = byeCount[m.playerA]! + 1;
            points[m.playerA] = points[m.playerA]! + 1;
          }
          continue;
        }

        if (m.playerA.isNotEmpty && m.playerB.isNotEmpty) {
          playedPairs.add(pairKey(m.playerA, m.playerB));
        }

        if (m.isFinished) {
          if (m.scoreA > m.scoreB && points.containsKey(m.playerA)) {
            points[m.playerA] = points[m.playerA]! + 3;
          } else if (m.scoreB > m.scoreA && points.containsKey(m.playerB)) {
            points[m.playerB] = points[m.playerB]! + 3;
          } else if (m.scoreA == m.scoreB) {
            if (points.containsKey(m.playerA)) {
              points[m.playerA] = points[m.playerA]! + 1;
            }
            if (points.containsKey(m.playerB)) {
              points[m.playerB] = points[m.playerB]! + 1;
            }
          }
        }
      }

      final ordered = List<String>.from(cleaned);
      ordered.shuffle(random);
      if (safeRound > 1) {
        ordered.sort((a, b) {
          final byPoints = (points[b] ?? 0).compareTo(points[a] ?? 0);
          if (byPoints != 0) return byPoints;
          return (byeCount[a] ?? 0).compareTo(byeCount[b] ?? 0);
        });
      }

      final remaining = List<String>.from(ordered);

      if (remaining.length.isOdd) {
        int byeIdx = remaining.length - 1;
        for (int i = remaining.length - 1; i >= 0; i--) {
          if ((byeCount[remaining[i]] ?? 0) <
              (byeCount[remaining[byeIdx]] ?? 0)) {
            byeIdx = i;
            break;
          }
        }
        final byePlayer = remaining.removeAt(byeIdx);
        pairs.add((byePlayer, 'BYE'));
      }

      while (remaining.length >= 2) {
        final a = remaining.removeAt(0);
        int chosenIdx = 0;
        for (int i = 0; i < remaining.length; i++) {
          if (!playedPairs.contains(pairKey(a, remaining[i]))) {
            chosenIdx = i;
            break;
          }
        }
        final b = remaining.removeAt(chosenIdx);
        pairs.add((a, b));
      }
    } else {
      // Sistem Gugur (Single Elimination)
      List<String> pool;
      final thirdPlaceLosers = <String>[];

      if (safeRound > 1 && previousMatches.isNotEmpty) {
        final prevRoundMatches = previousMatches
            .where((m) => m.roundNumber == safeRound - 1)
            .toList();
        final sourceMatches = prevRoundMatches.isNotEmpty
            ? prevRoundMatches
            : previousMatches;

        final playablePrevMatches = sourceMatches
            .where(
              (m) => m.playerB.trim().toUpperCase() != 'BYE' && m.isFinished,
            )
            .toList();

        // Jika babak sebelumnya tepat 2 laga nyata (Semifinal), siapkan laga Perebutan Juara 3
        if (playablePrevMatches.length == 2) {
          for (final pm in playablePrevMatches) {
            final a = pm.playerA.trim();
            final b = pm.playerB.trim();
            final loser = pm.scoreA >= pm.scoreB ? b : a;
            if (loser.isNotEmpty) {
              thirdPlaceLosers.add(loser);
            }
          }
        }

        final winners = <String>[];
        for (final m in sourceMatches) {
          final isByeMatch = m.playerB.trim().toUpperCase() == 'BYE';
          if (isByeMatch) {
            winners.add(m.playerA.trim());
          } else if (m.isFinished) {
            if (m.scoreA > m.scoreB) {
              winners.add(m.playerA.trim());
            } else if (m.scoreB > m.scoreA) {
              winners.add(m.playerB.trim());
            } else {
              winners.add(m.playerA.trim());
            }
          }
        }
        pool = winners.where((e) => e.isNotEmpty && e != 'BYE').toList();
      } else {
        pool = participants
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        pool.shuffle(random);
      }

      if (pool.length < 2) return [];

      var bracketSize = 1;
      while (bracketSize < pool.length) {
        bracketSize <<= 1;
      }
      final byeCount = bracketSize - pool.length;
      final activePlayersCount = pool.length - byeCount;

      for (var i = 0; i < activePlayersCount; i += 2) {
        pairs.add((pool[i], pool[i + 1]));
      }
      for (var i = activePlayersCount; i < pool.length; i++) {
        pairs.add((pool[i], 'BYE'));
      }

      if (thirdPlaceLosers.length == 2) {
        pairs.add((thirdPlaceLosers[0], thirdPlaceLosers[1]));
      }
    }

    if (pairs.isEmpty) return [];

    final safeCourts = courts < 1 ? 1 : courts;
    final stepMinutes = matchDurationMinutes + breakMinutes;
    int playableIndex = 0;

    return List.generate(pairs.length, (index) {
      final isBye = pairs[index].$2.toUpperCase() == 'BYE';
      final slotIndex = isBye ? 0 : (playableIndex ~/ safeCourts);
      final courtNumber = isBye ? 1 : ((playableIndex % safeCourts) + 1);
      final slotTime = isBye
          ? startTime
          : startTime.add(Duration(minutes: slotIndex * stepMinutes));

      if (!isBye) {
        playableIndex++;
      }

      return GeneratedMatchDraft(
        roundNumber: safeRound,
        matchOrder: index + 1,
        playerA: pairs[index].$1,
        playerB: pairs[index].$2,
        scheduledAt: slotTime,
        court: courtNumber,
      );
    });
  }
}
