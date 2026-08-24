class VacationScheduleResponseDTO {
  final int? id;
  final String employeeFullName;
  final String departmentName;
  final String vacationMonth;

  VacationScheduleResponseDTO({
    this.id,
    required this.employeeFullName,
    required this.departmentName,
    required this.vacationMonth,
  });

  factory VacationScheduleResponseDTO.fromMap(Map<String, dynamic> m) =>
      VacationScheduleResponseDTO(
        id: m['id'] as int?,
        employeeFullName: m['employeeFullName'] as String? ?? '',
        departmentName: m['departmentName'] as String? ?? '',
        vacationMonth: m['vacationMonth'] as String? ?? '',
      );
}

class VacationScheduleCreateDTO {
  final String employeeName;
  final String departmentName;
  final String vacationMonth;

  VacationScheduleCreateDTO({
    required this.employeeName,
    required this.departmentName,
    required this.vacationMonth,
  });

  Map<String, dynamic> toMap() => {
        'employeeName': employeeName,
        'departmentName': departmentName,
        'vacationMonth': vacationMonth,
      };
}

class VacationEmployeeDTO {
  final int? id;
  final String fullName;

  VacationEmployeeDTO({this.id, required this.fullName});

  factory VacationEmployeeDTO.fromMap(Map<String, dynamic> m) =>
      VacationEmployeeDTO(
        id: m['id'] as int?,
        fullName: m['fullName'] as String? ?? '',
      );
}

class VacationScheduleArchiveDTO {
  final int? id;
  final String employeeName;
  final String departmentName;
  final String vacationMonth;
  final String archivedAt;

  VacationScheduleArchiveDTO({
    this.id,
    required this.employeeName,
    required this.departmentName,
    required this.vacationMonth,
    required this.archivedAt,
  });

  factory VacationScheduleArchiveDTO.fromMap(Map<String, dynamic> m) =>
      VacationScheduleArchiveDTO(
        id: m['id'] as int?,
        employeeName: m['employeeName'] as String? ?? '',
        departmentName: m['departmentName'] as String? ?? '',
        vacationMonth: m['vacationMonth'] as String? ?? '',
        archivedAt: m['archivedAt'] as String? ?? '',
      );
}

const vacationMonths = [
  'YANVAR', 'FEVRAL', 'MART', 'APREL', 'MAY', 'IYUN',
  'IYUL', 'AVGUST', 'SENTABR', 'OKTABR', 'NOYABR', 'DEKABR'
];

const vacationMonthsRu = [
  'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь',
  'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'
];

String vacationMonthRu(String eng) {
  final idx = vacationMonths.indexOf(eng);
  return idx >= 0 ? vacationMonthsRu[idx] : eng;
}
