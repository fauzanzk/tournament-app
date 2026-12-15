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

class GenerateTournamentSchedule {
  List<GeneratedMatchDraft> call({
    required List<String> participants,
    required String format,
    required DateTime startTime,
    int matchDurationMinutes = 30,
    int breakMinutes = 10,
    int courts = 1,
    int? seed,
  }) {
    final cleaned = participants
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (cleaned.length < 2) return [];

    final random = seed != null ? Random(seed) : Random.secure();
    final shuffled = List<String>.from(cleaned)..shuffle(random);

    final pairs = <(String, String)>[];

    if (format == 'Swiss') {
      for (var i = 0; i < shuffled.length; i += 2) {
        final a = shuffled[i];
        final b = (i + 1 < shuffled.length) ? shuffled[i + 1] : 'BYE';
        pairs.add((a, b));
      }
    } else {
      var size = 1;
      while (size < shuffled.length) {
        size <<= 1;
      }
      final slots = List<String?>.from(shuffled);
      while (slots.length < size) {
        slots.add(null);
      }
      for (var i = 0; i < slots.length; i += 2) {
        final a = slots[i];
        final b = slots[i + 1];
        if (a == null && b == null) continue;
        final playerA = a ?? b!;
        final playerB = (a != null && b != null) ? b : 'BYE';
        pairs.add((playerA, playerB));
      }
    }

    final safeCourts = courts < 1 ? 1 : courts;
    final stepMinutes = matchDurationMinutes + breakMinutes;

    return List.generate(pairs.length, (index) {
      final slotIndex = index ~/ safeCourts;
      final courtNumber = (index % safeCourts) + 1;
      final slotTime = startTime.add(
        Duration(minutes: slotIndex * stepMinutes),
      );

      return GeneratedMatchDraft(
        roundNumber: 1,
        matchOrder: index + 1,
        playerA: pairs[index].$1,
        playerB: pairs[index].$2,
        scheduledAt: slotTime,
        court: courtNumber,
      );
    });
  }
}
