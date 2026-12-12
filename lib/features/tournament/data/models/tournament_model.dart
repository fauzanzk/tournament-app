import '../../domain/entities/tournament.dart';

class TournamentModel extends Tournament {
  const TournamentModel({
    required super.id,
    required super.name,
    required super.category,
    required super.format,
    required super.isLive,
    super.liveStreamUrl,
    required super.scheduleInfo,
    required super.detailInfo,
  });

  factory TournamentModel.fromJson(Map<String, dynamic> json) {
    return TournamentModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      format: json['format'] as String? ?? 'Single Elimination',
      isLive: json['is_live'] as bool? ?? false,
      liveStreamUrl: json['live_stream_url'] as String?,
      scheduleInfo: json['schedule_info'] as String? ?? '-',
      detailInfo: json['detail_info'] as String? ?? '-',
    );
  }
}
