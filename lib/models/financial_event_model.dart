class FinancialEvent {
  final String title;
  final String time;
  final String description;
  final String marketImpact;
  final String region;

  FinancialEvent({
    required this.title,
    required this.time,
    required this.description,
    required this.marketImpact,
    required this.region,
  });

  factory FinancialEvent.fromJson(Map<String, dynamic> json) {
    return FinancialEvent(
      title: json['title'] ?? '',
      time: json['time'] ?? '',
      description: json['description'] ?? '',
      marketImpact: json['marketImpact'] ?? '',
      region: json['region'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'time': time,
      'description': description,
      'marketImpact': marketImpact,
      'region': region,
    };
  }
}


