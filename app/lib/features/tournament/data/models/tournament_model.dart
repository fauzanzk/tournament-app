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
    final rawIsLive = json['isLive'] ?? json['is_live'];
    return TournamentModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      format: (json['format'] ?? '').toString(),
      isLive: rawIsLive == true || rawIsLive == 1,
      liveStreamUrl: (json['liveStreamUrl'] ?? json['live_stream_url'])
          ?.toString(),
      scheduleInfo: (json['scheduleInfo'] ?? json['schedule_info'] ?? '')
          .toString(),
      detailInfo: (json['detailInfo'] ?? json['detail_info'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'format': format,
      'isLive': isLive,
      'liveStreamUrl': liveStreamUrl,
      'scheduleInfo': scheduleInfo,
      'detailInfo': detailInfo,
    };
  }
}
