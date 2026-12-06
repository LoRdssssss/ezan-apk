class ZikirItem {
  const ZikirItem({
    required this.id,
    required this.title,
    required this.arabic,
    required this.meaningTr,
    required this.defaultTarget,
  });

  final String id;
  final String title;
  final String arabic;
  final String meaningTr;
  final int defaultTarget;

  factory ZikirItem.fromJson(Map<String, dynamic> json) {
    return ZikirItem(
      id: json['id'] as String,
      title: json['title'] as String,
      arabic: json['arabic'] as String,
      meaningTr: json['meaningTr'] as String,
      defaultTarget: (json['defaultTarget'] as num).toInt(),
    );
  }
}

class ReligiousDayEvent {
  const ReligiousDayEvent({
    required this.date,
    required this.hijri,
    required this.name,
    required this.source,
  });

  final String date;
  final String hijri;
  final String name;
  final String source;

  factory ReligiousDayEvent.fromJson(Map<String, dynamic> json) {
    return ReligiousDayEvent(
      date: json['date'] as String,
      hijri: json['hijri'] as String,
      name: json['name'] as String,
      source: json['source'] as String,
    );
  }
}
