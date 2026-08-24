class DepartmentResponseDTO {
  final int? id;
  final String name;

  DepartmentResponseDTO({this.id, required this.name});

  factory DepartmentResponseDTO.fromMap(Map<String, dynamic> m) =>
      DepartmentResponseDTO(
        id: m['id'] as int?,
        name: m['name'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {'name': name};
}
