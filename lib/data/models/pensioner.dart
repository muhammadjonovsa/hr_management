class Pensioner {
  final int? id;
  final int employeeId;
  final String pensionDate;
  final String reason;
  final String notes;
  final String createdAt;

  String fullNameDisplay;
  String birthDateDisplay;
  String departmentNameDisplay;
  String phoneNumberDisplay;

  Pensioner({
    this.id,
    required this.employeeId,
    required this.pensionDate,
    this.reason = '',
    this.notes = '',
    String? createdAt,
    this.fullNameDisplay = '',
    this.birthDateDisplay = '',
    this.departmentNameDisplay = '',
    this.phoneNumberDisplay = '',
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'employee_id': employeeId,
        'pension_date': pensionDate,
        'reason': reason,
        'notes': notes,
        'created_at': createdAt,
      };

  factory Pensioner.fromMap(Map<String, dynamic> m) => Pensioner(
        id: m['id'] as int?,
        employeeId: m['employee_id'] as int? ?? 0,
        pensionDate: m['pension_date'] as String? ?? '',
        reason: m['reason'] as String? ?? '',
        notes: m['notes'] as String? ?? '',
        createdAt: m['created_at'] as String?,
      );

  Pensioner copyWith({
    int? id,
    int? employeeId,
    String? pensionDate,
    String? reason,
    String? notes,
  }) =>
      Pensioner(
        id: id ?? this.id,
        employeeId: employeeId ?? this.employeeId,
        pensionDate: pensionDate ?? this.pensionDate,
        reason: reason ?? this.reason,
        notes: notes ?? this.notes,
        createdAt: createdAt,
        fullNameDisplay: fullNameDisplay,
        birthDateDisplay: birthDateDisplay,
        departmentNameDisplay: departmentNameDisplay,
        phoneNumberDisplay: phoneNumberDisplay,
      );
}
