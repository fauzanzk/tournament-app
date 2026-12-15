class Participant {
  final String id;
  final String tournamentId;
  final String name;

  const Participant({
    required this.id,
    required this.tournamentId,
    required this.name,
  });

  Participant copyWith({String? id, String? tournamentId, String? name}) {
    return Participant(
      id: id ?? this.id,
      tournamentId: tournamentId ?? this.tournamentId,
      name: name ?? this.name,
    );
  }
}
