class BracketMatch {
  final String id;
  final String tournamentId;
  final String roundLabel;
  final String playerA;
  final String playerB;
  final int scoreA;
  final int scoreB;
  final bool isFinished;

  const BracketMatch({
    required this.id,
    required this.tournamentId,
    required this.roundLabel,
    required this.playerA,
    required this.playerB,
    this.scoreA = 0,
    this.scoreB = 0,
    this.isFinished = false,
  });

  factory BracketMatch.fromJson(Map<String, dynamic> json) {
    return BracketMatch(
      id: json['id'].toString(),
      tournamentId: json['tournamentId'].toString(),
      roundLabel: (json['roundLabel'] ?? '').toString(),
      playerA: (json['playerA'] ?? '').toString(),
      playerB: (json['playerB'] ?? '').toString(),
      scoreA: (json['scoreA'] as num?)?.toInt() ?? 0,
      scoreB: (json['scoreB'] as num?)?.toInt() ?? 0,
      isFinished: json['isFinished'] == true || json['isFinished'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tournamentId': tournamentId,
      'roundLabel': roundLabel,
      'playerA': playerA,
      'playerB': playerB,
      'scoreA': scoreA,
      'scoreB': scoreB,
      'isFinished': isFinished,
    };
  }

  BracketMatch copyWith({
    String? id,
    String? tournamentId,
    String? roundLabel,
    String? playerA,
    String? playerB,
    int? scoreA,
    int? scoreB,
    bool? isFinished,
  }) {
    return BracketMatch(
      id: id ?? this.id,
      tournamentId: tournamentId ?? this.tournamentId,
      roundLabel: roundLabel ?? this.roundLabel,
      playerA: playerA ?? this.playerA,
      playerB: playerB ?? this.playerB,
      scoreA: scoreA ?? this.scoreA,
      scoreB: scoreB ?? this.scoreB,
      isFinished: isFinished ?? this.isFinished,
    );
  }
}
