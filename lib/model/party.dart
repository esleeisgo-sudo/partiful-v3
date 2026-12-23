class Party {
  final String id;
  final String title;
  final String host;
  final String date;
  final String location;
  final String description;
  final String themeColor;
  final String themeEmoji;
  final String dressCode;
  final int totalBudget;
  final int maxMembers;
  final int goingCount;
  final String userRsvp; // 'Going', 'Maybe', "Can't Go"

  const Party({
    required this.id,
    required this.title,
    required this.host,
    required this.date,
    required this.location,
    required this.description,
    required this.themeColor,
    required this.themeEmoji,
    required this.dressCode,
    required this.totalBudget,
    required this.maxMembers,
    required this.goingCount,
    required this.userRsvp,
  });

  int get perPersonCost =>
      goingCount > 0 ? (totalBudget / goingCount).round() : totalBudget;

  factory Party.fromJson(Map<String, dynamic> json) {
    return Party(
      id: json['id'].toString(),
      title: json['title'] ?? '',
      host: json['host'] ?? '',
      date: json['date'] ?? '',
      location: json['location'] ?? '',
      description: json['description'] ?? '',
      themeColor: json['themeColor'] ?? '#6366F1',
      themeEmoji: json['themeEmoji'] ?? '🎉',
      dressCode: json['dressCode'] ?? '자유 복장',
      totalBudget: (json['totalBudget'] ?? 0) as int,
      maxMembers: (json['maxMembers'] ?? 10) as int,
      goingCount: (json['goingCount'] ?? 1) as int,
      userRsvp: json['userRsvp'] ?? 'Maybe',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'host': host,
      'date': date,
      'location': location,
      'description': description,
      'themeColor': themeColor,
      'themeEmoji': themeEmoji,
      'dressCode': dressCode,
      'totalBudget': totalBudget,
      'maxMembers': maxMembers,
      'goingCount': goingCount,
      'userRsvp': userRsvp,
    };
  }

  Party copyWith({
    int? goingCount,
    String? userRsvp,
  }) {
    return Party(
      id: id,
      title: title,
      host: host,
      date: date,
      location: location,
      description: description,
      themeColor: themeColor,
      themeEmoji: themeEmoji,
      dressCode: dressCode,
      totalBudget: totalBudget,
      maxMembers: maxMembers,
      goingCount: goingCount ?? this.goingCount,
      userRsvp: userRsvp ?? this.userRsvp,
    );
  }
}