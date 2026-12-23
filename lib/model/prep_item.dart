class PrepItem {
  final String id;
  final String partyId;
  final String name;
  final String assignee;
  final bool isChecked;

  const PrepItem({
    required this.id,
    required this.partyId,
    required this.name,
    required this.assignee,
    required this.isChecked,
  });

  factory PrepItem.fromJson(Map<String, dynamic> json) {
    return PrepItem(
      id: json['id'].toString(),
      partyId: json['partyId'].toString(),
      name: json['name'] ?? '',
      assignee: json['assignee'] ?? '미정',
      isChecked: (json['isChecked'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'partyId': partyId,
      'name': name,
      'assignee': assignee,
      'isChecked': isChecked,
    };
  }

  PrepItem copyWith({
    String? assignee,
    bool? isChecked,
  }) {
    return PrepItem(
      id: id,
      partyId: partyId,
      name: name,
      assignee: assignee ?? this.assignee,
      isChecked: isChecked ?? this.isChecked,
    );
  }
}