class MedicalRecord {
  final int? id;
  final int employeeId;
  final String diagnosis;
  final String startDate;
  final String endDate;
  final String notes;
  final String createdAt;

  String employeeNameDisplay;

  MedicalRecord({
    this.id,
    required this.employeeId,
    required this.diagnosis,
    required this.startDate,
    this.endDate = '',
    this.notes = '',
    String? createdAt,
    this.employeeNameDisplay = '',
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'employee_id': employeeId,
        'diagnosis': diagnosis,
        'start_date': startDate,
        'end_date': endDate,
        'notes': notes,
        'created_at': createdAt,
      };

  factory MedicalRecord.fromMap(Map<String, dynamic> m) => MedicalRecord(
        id: m['id'] as int?,
        employeeId: m['employee_id'] as int? ?? 0,
        diagnosis: m['diagnosis'] as String? ?? '',
        startDate: m['start_date'] as String? ?? '',
        endDate: m['end_date'] as String? ?? '',
        notes: m['notes'] as String? ?? '',
        createdAt: m['created_at'] as String?,
      );

  MedicalRecord copyWith({
    int? id,
    int? employeeId,
    String? diagnosis,
    String? startDate,
    String? endDate,
    String? notes,
  }) =>
      MedicalRecord(
        id: id ?? this.id,
        employeeId: employeeId ?? this.employeeId,
        diagnosis: diagnosis ?? this.diagnosis,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        notes: notes ?? this.notes,
        createdAt: createdAt,
        employeeNameDisplay: employeeNameDisplay,
      );
}
