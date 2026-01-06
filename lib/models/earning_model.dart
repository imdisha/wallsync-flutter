class Earning {
  final String companyName;
  final String time;
  final String? result;
  final String? revenue;
  final String? earningsPerShare;
  final String? eps;
  final String? summary;
  final DateTime? date;

  Earning({
    required this.companyName,
    required this.time,
    this.result,
    this.revenue,
    this.earningsPerShare,
    this.eps,
    this.summary,
    this.date,
  });

  factory Earning.fromJson(Map<String, dynamic> json) {
    return Earning(
      companyName: json['companyName'] ?? '',
      time: json['time'] ?? '',
      result: json['result'],
      revenue: json['revenue'],
      earningsPerShare: json['earningsPerShare'],
      eps: json['eps'],
      summary: json['summary'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'companyName': companyName,
      'time': time,
      'result': result,
      'revenue': revenue,
      'earningsPerShare': earningsPerShare,
      'eps': eps,
      'summary': summary,
      'date': date?.toIso8601String(),
    };
  }
}
