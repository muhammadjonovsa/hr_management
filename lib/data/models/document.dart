class HrDocument {
  final int? id;
  final int employeeId;
  final String type;
  final String? filePath;
  final String description;
  final String createdAt;

  HrDocument({
    this.id,
    required this.employeeId,
    required this.type,
    this.filePath,
    this.description = '',
    String? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'employee_id': employeeId,
        'type': type,
        'file_path': filePath,
        'description': description,
        'created_at': createdAt,
      };

  factory HrDocument.fromMap(Map<String, dynamic> m) => HrDocument(
        id: m['id'] as int?,
        employeeId: m['employee_id'] as int? ?? 0,
        type: m['type'] as String? ?? '',
        filePath: m['file_path'] as String?,
        description: m['description'] as String? ?? '',
        createdAt: m['created_at'] as String?,
      );

  HrDocument copyWith({
    int? id,
    int? employeeId,
    String? type,
    String? filePath,
    String? description,
  }) =>
      HrDocument(
        id: id ?? this.id,
        employeeId: employeeId ?? this.employeeId,
        type: type ?? this.type,
        filePath: filePath ?? this.filePath,
        description: description ?? this.description,
        createdAt: createdAt,
      );
}
