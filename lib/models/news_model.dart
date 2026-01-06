class NewsItem {
  final String title;
  final String description;
  final String? time;
  final String? source;
  final String? impact;

  NewsItem({
    required this.title,
    required this.description,
    this.time,
    this.source,
    this.impact,
  });

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    return NewsItem(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      time: json['time'],
      source: json['source'],
      impact: json['impact'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'time': time,
      'source': source,
      'impact': impact,
    };
  }
}


