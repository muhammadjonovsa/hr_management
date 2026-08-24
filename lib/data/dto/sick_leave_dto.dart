import '../../core/date_utils.dart';

class SickLeaveResponseDTO {
  final int? id;
  final String employeeFullName;
  final int days;
  final String startDate;
  final String endDate;
  final String diseaseName;

  SickLeaveResponseDTO({
    this.id,
    required this.employeeFullName,
    required this.days,
    required this.startDate,
    required this.endDate,
    required this.diseaseName,
  });

  factory SickLeaveResponseDTO.fromMap(Map<String, dynamic> m) =>
      SickLeaveResponseDTO(
        id: m['id'] as int?,
        employeeFullName: m['employeeFullName'] as String? ?? '',
        days: m['days'] as int? ?? 0,
        startDate: m['startDate'] as String? ?? '',
        endDate: m['endDate'] as String? ?? '',
        diseaseName: m['diseaseName'] as String? ?? '',
      );

  // Backend bug compensation: the server swaps employeeFullName <-> diseaseName
  // on create. Detect by cross-checking against the known employee list so the
  // fix self-heals if the backend is corrected.
  static ({String employeeFullName, String diseaseName}) resolveServerSwap({
    required String employeeFullName,
    required String diseaseName,
    required Set<String> knownEmployeeNames,
  }) {
    final swapped = knownEmployeeNames.isNotEmpty &&
        !knownEmployeeNames.contains(employeeFullName) &&
        knownEmployeeNames.contains(diseaseName);
    return swapped
        ? (employeeFullName: diseaseName, diseaseName: employeeFullName)
        : (employeeFullName: employeeFullName, diseaseName: diseaseName);
  }

  Map<String, dynamic> toMap() => {
        'employeeFullName': employeeFullName,
        'days': days,
        'startDate': startDate,
        'endDate': endDate,
        'diseaseName': diseaseName,
      };
}

class SickLeaveCreateDTO {
  final String employeeFullName;
  final String startDate;
  final String endDate;
  final int days;
  final String diseaseName;

  SickLeaveCreateDTO({
    required this.employeeFullName,
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.diseaseName,
  });

  Map<String, dynamic> toMap() => {
        'employeeFullName': employeeFullName,
        'startDate': toApiDate(startDate),
        'endDate': toApiDate(endDate),
        'days': days,
        'diseaseName': diseaseName,
      };
}

class SickLeaveArchiveDTO {
  final int? id;
  final String employeeName;
  final String startDate;
  final String endDate;
  final int days;
  final String diseaseName;
  final int year;
  final String archivedAt;

  SickLeaveArchiveDTO({
    this.id,
    required this.employeeName,
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.diseaseName,
    required this.year,
    required this.archivedAt,
  });

  factory SickLeaveArchiveDTO.fromMap(Map<String, dynamic> m) =>
      SickLeaveArchiveDTO(
        id: m['id'] as int?,
        employeeName: m['employeeName'] as String? ?? '',
        startDate: m['startDate'] as String? ?? '',
        endDate: m['endDate'] as String? ?? '',
        days: m['days'] as int? ?? 0,
        diseaseName: m['diseaseName'] as String? ?? '',
        year: m['year'] as int? ?? 0,
        archivedAt: m['archivedAt'] as String? ?? '',
      );
}
