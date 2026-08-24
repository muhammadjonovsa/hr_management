class Vacation {
  final int? id;
  final int employeeId;
  final String startDate;
  final String endDate;
  final String type;
  final String status;
  final String createdAt;

  String employeeNameDisplay;
  String departmentNameDisplay;

  Vacation({
    this.id,
    required this.employeeId,
    required this.startDate,
    required this.endDate,
    this.type = 'annual',
    this.status = 'pending',
    String? createdAt,
    this.employeeNameDisplay = '',
    this.departmentNameDisplay = '',
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'employee_id': employeeId,
        'start_date': startDate,
        'end_date': endDate,
        'type': type,
        'status': status,
        'created_at': createdAt,
      };

  factory Vacation.fromMap(Map<String, dynamic> m) => Vacation(
        id: m['id'] as int?,
        employeeId: m['employee_id'] as int? ?? 0,
        startDate: m['start_date'] as String? ?? '',
        endDate: m['end_date'] as String? ?? '',
        type: m['type'] as String? ?? 'annual',
        status: m['status'] as String? ?? 'pending',
        createdAt: m['created_at'] as String?,
      );

  Vacation copyWith({
    int? id,
    int? employeeId,
    String? startDate,
    String? endDate,
    String? type,
    String? status,
  }) =>
      Vacation(
        id: id ?? this.id,
        employeeId: employeeId ?? this.employeeId,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        type: type ?? this.type,
        status: status ?? this.status,
        createdAt: createdAt,
        employeeNameDisplay: employeeNameDisplay,
        departmentNameDisplay: departmentNameDisplay,
      );
}
