class Award {
  final int? id;
  final int employeeId;
  final String type;
  final String description;
  final String date;
  final String createdAt;

  String employeeNameDisplay;

  Award({
    this.id,
    required this.employeeId,
    required this.type,
    this.description = '',
    required this.date,
    String? createdAt,
    this.employeeNameDisplay = '',
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'employee_id': employeeId,
        'type': type,
        'description': description,
        'date': date,
        'created_at': createdAt,
      };

  factory Award.fromMap(Map<String, dynamic> m) => Award(
        id: m['id'] as int?,
        employeeId: m['employee_id'] as int? ?? 0,
        type: m['type'] as String? ?? '',
        description: m['description'] as String? ?? '',
        date: m['date'] as String? ?? '',
        createdAt: m['created_at'] as String?,
      );

  Award copyWith({
    int? id,
    int? employeeId,
    String? type,
    String? description,
    String? date,
  }) =>
      Award(
        id: id ?? this.id,
        employeeId: employeeId ?? this.employeeId,
        type: type ?? this.type,
        description: description ?? this.description,
        date: date ?? this.date,
        createdAt: createdAt,
        employeeNameDisplay: employeeNameDisplay,
      );
}
