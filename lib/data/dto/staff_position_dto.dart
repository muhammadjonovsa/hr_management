class StaffPositionResponseDTO {
  final int? id;
  final String positionName;

  StaffPositionResponseDTO({this.id, required this.positionName});

  factory StaffPositionResponseDTO.fromMap(Map<String, dynamic> m) =>
      StaffPositionResponseDTO(
        id: m['id'] as int?,
        positionName: m['positionName'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {'positionName': positionName};
}

class StaffPositionCreateDTO {
  final String positionName;
  final String departmentName;
  final int totalSlots;
  final int occupiedSlots;

  StaffPositionCreateDTO({
    required this.positionName,
    required this.departmentName,
    required this.totalSlots,
    required this.occupiedSlots,
  });

  Map<String, dynamic> toMap() => {
        'positionName': positionName,
        'departmentName': departmentName,
        'totalSlots': totalSlots,
        'occupiedSlots': occupiedSlots,
      };
}

class VacancyResponseDTO {
  final String departmentName;
  final String positionName;
  final int totalSlots;
  final int occupiedSlots;
  final int vacantSlots;

  VacancyResponseDTO({
    required this.departmentName,
    required this.positionName,
    required this.totalSlots,
    required this.occupiedSlots,
    required this.vacantSlots,
  });

  factory VacancyResponseDTO.fromMap(Map<String, dynamic> m) =>
      VacancyResponseDTO(
        departmentName: m['departmentName'] as String? ?? '',
        positionName: m['positionName'] as String? ?? '',
        totalSlots: m['totalSlots'] as int? ?? 0,
        occupiedSlots: m['occupiedSlots'] as int? ?? 0,
        vacantSlots: m['vacantSlots'] as int? ?? 0,
      );
}
