class Position {
  final int? id;
  final String name;
  final int departmentId;
  final int totalSlots;
  final int occupiedSlots;

  Position({
    this.id,
    required this.name,
    required this.departmentId,
    this.totalSlots = 0,
    this.occupiedSlots = 0,
  });

  bool get isFull => totalSlots > 0 && occupiedSlots >= totalSlots;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'department_id': departmentId,
        'totalSlots': totalSlots,
        'occupiedSlots': occupiedSlots,
      };

  factory Position.fromMap(Map<String, dynamic> m) => Position(
        id: m['id'] as int?,
        name: m['name'] as String? ?? '',
        departmentId: m['department_id'] as int? ?? 0,
        totalSlots: m['totalSlots'] as int? ?? 0,
        occupiedSlots: m['occupiedSlots'] as int? ?? 0,
      );

  Position copyWith({
    int? id,
    String? name,
    int? departmentId,
    int? totalSlots,
    int? occupiedSlots,
  }) =>
      Position(
        id: id ?? this.id,
        name: name ?? this.name,
        departmentId: departmentId ?? this.departmentId,
        totalSlots: totalSlots ?? this.totalSlots,
        occupiedSlots: occupiedSlots ?? this.occupiedSlots,
      );
}
