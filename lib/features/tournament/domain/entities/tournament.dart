class Tournament {
  final String id;
  final String name;
  final String category;
  final String format;
  final bool isLive;
  final String? liveStreamUrl;
  final String scheduleInfo;
  final String detailInfo;

  const Tournament({
    required this.id,
    required this.name,
    required this.category,
    required this.format,
    required this.isLive,
    this.liveStreamUrl,
    required this.scheduleInfo,
    required this.detailInfo,
  });
}
