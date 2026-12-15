import '../../domain/entities/participant.dart';

class ParticipantModel extends Participant {
  const ParticipantModel({
    required super.id,
    required super.tournamentId,
    required super.name,
  });

  factory ParticipantModel.fromJson(
    Map<String, dynamic> json, {
    String? fallbackTournamentId,
  }) {
    final rawTournamentId =
        json['tournamentId'] ??
        json['tournament_id'] ??
        fallbackTournamentId ??
        '';
    return ParticipantModel(
      id: (json['id'] ?? '').toString(),
      tournamentId: rawTournamentId.toString(),
      name: (json['name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tournamentId': tournamentId,
      'tournament_id': tournamentId,
      'name': name,
    };
  }
}
