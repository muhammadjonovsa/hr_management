import '../../core/date_utils.dart';

class EmployeeResponseDTO {
  final int? id;
  final String fullName;
  final String rank;
  final String departmentName;
  final String staffPositionName;
  final String birthDate;
  final String address;
  final String phone;
  final String employmentDate;
  final String rankAssignedDate;
  final int awardCountFromOffice;
  final int appreciationCountFromTashkent;
  final String? nextAttestationDate;
  final String? nextAttestation;

  EmployeeResponseDTO({
    this.id,
    required this.fullName,
    required this.rank,
    required this.departmentName,
    required this.staffPositionName,
    required this.birthDate,
    required this.address,
    required this.employmentDate,
    required this.rankAssignedDate,
    this.phone = '',
    this.awardCountFromOffice = 0,
    this.appreciationCountFromTashkent = 0,
    this.nextAttestationDate,
    this.nextAttestation,
  });

  factory EmployeeResponseDTO.fromMap(Map<String, dynamic> m) =>
      EmployeeResponseDTO(
        id: m['id'] as int?,
        fullName: m['fullName'] as String? ?? '',
        rank: m['rank'] as String? ?? '',
        departmentName: m['departmentName'] as String? ?? '',
        staffPositionName: m['staffPositionName'] as String? ?? '',
        birthDate: m['birthDate'] as String? ?? '',
        address: m['address'] as String? ?? '',
        phone: (m['phoneNumber'] as String? ?? m['phone'] as String? ?? ''),
        employmentDate: m['employmentDate'] as String? ?? '',
        rankAssignedDate: m['rankAssignedDate'] as String? ?? '',
        awardCountFromOffice: m['awardCountFromOffice'] as int? ?? 0,
        appreciationCountFromTashkent:
            m['appreciationCountFromTashkent'] as int? ?? 0,
        nextAttestationDate: m['nextAttestationDate'] as String?,
        nextAttestation: m['nextAttestation'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'fullName': fullName,
        'rank': rank,
        'departmentName': departmentName,
        'staffPositionName': staffPositionName,
        'birthDate': birthDate,
        'address': address,
        'employmentDate': employmentDate,
        'rankAssignedDate': rankAssignedDate,
        'awardCountFromOffice': awardCountFromOffice,
        'appreciationCountFromTashkent': appreciationCountFromTashkent,
      };
}

class EmployeeDeleteDTO {
  final String employeeFullName;
  final String retirementReason;
  final bool archive;

  EmployeeDeleteDTO({
    required this.employeeFullName,
    required this.retirementReason,
    this.archive = true,
  });

  Map<String, dynamic> toMap() => {
        'employeeFullName': employeeFullName,
        'retirementReason': retirementReason,
        'archive': archive,
      };
}

class YoungEmployeeDTO {
  final int? id;
  final String employeeFullName;
  final String employmentDate;

  YoungEmployeeDTO({this.id, required this.employeeFullName, required this.employmentDate});

  factory YoungEmployeeDTO.fromMap(Map<String, dynamic> m) => YoungEmployeeDTO(
        id: m['id'] as int?,
        employeeFullName: m['employeeFullName'] as String? ?? '',
        employmentDate: m['employmentDate'] as String? ?? '',
      );
}

class StaffTableResponseDTO {
  final String position;
  final String employee;

  StaffTableResponseDTO({required this.position, required this.employee});

  factory StaffTableResponseDTO.fromMap(Map<String, dynamic> m) =>
      StaffTableResponseDTO(
        position: m['position'] as String? ?? '',
        employee: m['employee'] as String? ?? '',
      );
}

class ArchiveEmployeeDTO {
  final int? id;
  final String fullName;
  final String birthDate;
  final String employmentDate;
  final String leavingDate;
  final String departmentName;
  final String positionName;
  final String retirementReason;

  ArchiveEmployeeDTO({
    this.id,
    required this.fullName,
    required this.birthDate,
    required this.employmentDate,
    required this.leavingDate,
    required this.departmentName,
    required this.positionName,
    required this.retirementReason,
  });

  factory ArchiveEmployeeDTO.fromMap(Map<String, dynamic> m) =>
      ArchiveEmployeeDTO(
        id: m['id'] as int?,
        fullName: m['fullName'] as String? ?? '',
        birthDate: m['birthDate'] as String? ?? '',
        employmentDate: m['employmentDate'] as String? ?? '',
        leavingDate: m['leavingDate'] as String? ?? '',
        departmentName: m['departmentName'] as String? ?? '',
        positionName: m['positionName'] as String? ?? '',
        retirementReason: m['retirementReason'] as String? ?? '',
      );
}

class EmployeeNameDTO {
  final int? id;
  final String fullName;

  EmployeeNameDTO({this.id, required this.fullName});

  factory EmployeeNameDTO.fromMap(Map<String, dynamic> m) => EmployeeNameDTO(
        id: m['id'] as int?,
        fullName: m['fullName'] as String? ?? '',
      );
}

class EmployeeCreateDTO {
  final String fullName;
  final String rank;
  final String departmentName;
  final String staffPositionName;
  final String birthDate;
  final String address;
  final String phoneNumber;
  final String employmentDate;
  final String rankAssignedDate;
  final int awardCountFromOffice;
  final int appreciationCountFromTashkent;

  EmployeeCreateDTO({
    required this.fullName,
    required this.rank,
    required this.departmentName,
    required this.staffPositionName,
    required this.birthDate,
    required this.address,
    this.phoneNumber = '',
    required this.employmentDate,
    required this.rankAssignedDate,
    this.awardCountFromOffice = 0,
    this.appreciationCountFromTashkent = 0,
  });

  Map<String, dynamic> toMap() => {
        'fullName': fullName,
        'rank': rank,
        'departmentName': departmentName,
        'staffPositionName': staffPositionName,
        'birthDate': toApiDate(birthDate),
        'address': address,
        'phoneNumber': phoneNumber,
        'employmentDate': toApiDate(employmentDate),
        'rankAssignedDate': toApiDate(rankAssignedDate),
        'awardCountFromOffice': awardCountFromOffice,
        'appreciationCountFromTashkent': appreciationCountFromTashkent,
      };
}
