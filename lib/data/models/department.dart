class Department {
  final int? id;
  final String name;
  final int? parentId;

  Department({this.id, required this.name, this.parentId});

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'parent_id': parentId,
      };

  factory Department.fromMap(Map<String, dynamic> m) => Department(
        id: m['id'] as int?,
        name: m['name'] as String? ?? '',
        parentId: m['parent_id'] as int?,
      );

  Department copyWith({int? id, String? name, int? parentId}) => Department(
        id: id ?? this.id,
        name: name ?? this.name,
        parentId: parentId ?? this.parentId,
      );
}
