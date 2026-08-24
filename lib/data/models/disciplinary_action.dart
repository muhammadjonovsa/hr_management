class DisciplinaryAction {
  final int? id;
  final int employeeId;
  final String type;
  final String description;
  final String date;
  final String status;
  final String? removedDate;
  final String createdAt;

  String employeeNameDisplay;

  DisciplinaryAction({
    this.id,
    required this.employeeId,
    required this.type,
    this.description = '',
    required this.date,
    this.status = 'active',
    this.removedDate,
    String? createdAt,
    this.employeeNameDisplay = '',
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'employee_id': employeeId,
        'type': type,
        'description': description,
        'date': date,
        'status': status,
        'removed_date': removedDate,
        'created_at': createdAt,
      };

  factory DisciplinaryAction.fromMap(Map<String, dynamic> m) =>
      DisciplinaryAction(
        id: m['id'] as int?,
        employeeId: m['employee_id'] as int? ?? 0,
        type: m['type'] as String? ?? '',
        description: m['description'] as String? ?? '',
        date: m['date'] as String? ?? '',
        status: m['status'] as String? ?? 'active',
        removedDate: m['removed_date'] as String?,
        createdAt: m['created_at'] as String?,
      );

  DisciplinaryAction copyWith({
    int? id,
    int? employeeId,
    String? type,
    String? description,
    String? date,
    String? status,
    String? removedDate,
  }) =>
      DisciplinaryAction(
        id: id ?? this.id,
        employeeId: employeeId ?? this.employeeId,
        type: type ?? this.type,
        description: description ?? this.description,
        date: date ?? this.date,
        status: status ?? this.status,
        removedDate: removedDate ?? this.removedDate,
        createdAt: createdAt,
        employeeNameDisplay: employeeNameDisplay,
      );
}
