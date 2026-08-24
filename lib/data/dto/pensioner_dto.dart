import '../../core/date_utils.dart';

class PensionerResponseDTO {
  final int? id;
  final String fullName;
  final String birthDate;
  final String retirementDate;
  final String departmentName;
  final String phoneNumber;
  final String retirementReason;

  PensionerResponseDTO({
    this.id,
    required this.fullName,
    required this.birthDate,
    required this.retirementDate,
    required this.departmentName,
    required this.phoneNumber,
    required this.retirementReason,
  });

  factory PensionerResponseDTO.fromMap(Map<String, dynamic> m) =>
      PensionerResponseDTO(
        id: m['id'] as int?,
        fullName: m['fullName'] as String? ?? '',
        birthDate: m['birthDate'] as String? ?? '',
        retirementDate: m['retirementDate'] as String? ?? '',
        departmentName: m['departmentName'] as String? ?? '',
        phoneNumber: m['phoneNumber'] as String? ?? '',
        retirementReason: m['retirementReason'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'fullName': fullName,
        'birthDate': birthDate,
        'retirementDate': retirementDate,
        'departmentName': departmentName,
        'phoneNumber': phoneNumber,
        'retirementReason': retirementReason,
        'employeeId': null,
      };
}

class PensionerCreateDTO {
  final String fullName;
  final String birthDate;
  final String retirementDate;
  final String departmentName;
  final String phoneNumber;
  final String retirementReason;
  final int? employeeId;

  PensionerCreateDTO({
    required this.fullName,
    required this.birthDate,
    required this.retirementDate,
    required this.departmentName,
    required this.phoneNumber,
    required this.retirementReason,
    this.employeeId,
  });

  Map<String, dynamic> toMap() => {
        'fullName': fullName,
        'birthDate': toApiDate(birthDate),
        'retirementDate': toApiDate(retirementDate),
        'departmentName': departmentName,
        'phoneNumber': phoneNumber,
        'retirementReason': retirementReason,
        if (employeeId != null) 'employeeId': employeeId,
      };
}

const retirementReasons = ['PENSIYA', 'ROTATSIYA', 'OZ_XOXISHIGA_KORA', 'SALBIY', 'SABAB_TUFAYLI'];

String retirementReasonRu(String eng) {
  switch (eng) {
    case 'PENSIYA': return 'Нафақага чиқиш';
    case 'ROTATSIYA': return 'Ротатсия';
    case 'OZ_XOXISHIGA_KORA': return 'Ўз ҳоҳишига кўра';
    case 'SALBIY': return 'Салбий сабаб';
    case 'SABAB_TUFAYLI': return 'Сабаб туфайли';
    default: return eng;
  }
}
