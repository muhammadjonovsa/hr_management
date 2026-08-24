import '../../core/date_utils.dart';

class PunishmentResponseDTO {
  final int? id;
  final String employeeFullName;
  final int punishmentCount;
  final String punishmentType;
  final String punishmentDate;

  PunishmentResponseDTO({
    this.id,
    required this.employeeFullName,
    required this.punishmentCount,
    required this.punishmentType,
    required this.punishmentDate,
  });

  factory PunishmentResponseDTO.fromMap(Map<String, dynamic> m) =>
      PunishmentResponseDTO(
        id: m['id'] as int?,
        employeeFullName: m['employeeFullName'] as String? ?? '',
        punishmentCount: m['punishmentCount'] as int? ?? 0,
        punishmentType: m['punishmentType'] as String? ?? '',
        punishmentDate: m['punishmentDate'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'employeeFullName': employeeFullName,
        'punishmentCount': punishmentCount,
        'punishmentType': punishmentType,
        'punishmentDate': punishmentDate,
      };
}

class PunishmentCreateDTO {
  final String employeeFullName;
  final int punishmentCount;
  final String punishmentType;
  final String punishmentDate;

  PunishmentCreateDTO({
    required this.employeeFullName,
    required this.punishmentCount,
    required this.punishmentType,
    required this.punishmentDate,
  });

  Map<String, dynamic> toMap() => {
        'employeeFullName': employeeFullName,
        'punishmentCount': punishmentCount,
        'punishmentType': punishmentType,
        'punishmentDate': toApiDate(punishmentDate),
      };
}

const punishmentTypes = ['WARNING', 'REPRIMAND', 'STRICT_REPRIMAND', 'FINE'];

const punishmentTypeLabels = <String, String>{
  'WARNING': 'Ҳайфсан',
  'REPRIMAND': 'Малъамат',
  'STRICT_REPRIMAND': 'Қатъий малъамат',
  'FINE': 'Жарима',
};

String punishmentTypeLabel(String key) => punishmentTypeLabels[key] ?? key;

String punishmentTypeKey(String labelOrKey) {
  if (punishmentTypes.contains(labelOrKey)) return labelOrKey;
  for (final entry in punishmentTypeLabels.entries) {
    if (entry.value == labelOrKey) return entry.key;
  }
  return '';
}
