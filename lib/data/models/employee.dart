class Employee {
  final int? id;
  final String firstName;
  final String lastName;
  final String patronymic;
  final String birthDate;
  final String address;
  final String phone;
  final String email;
  final int? managerId;
  final int positionId;
  final int departmentId;
  final String rank;
  final String status;
  final String hireDate;
  final String? photoPath;
  final String createdAt;
  final String updatedAt;

  String departmentNameStr;
  String staffPositionNameStr;
  String _fullNameOverride;

  Employee({
    this.id,
    required this.firstName,
    required this.lastName,
    this.patronymic = '',
    this.birthDate = '',
    this.address = '',
    this.phone = '',
    this.email = '',
    this.managerId,
    this.positionId = 0,
    this.departmentId = 0,
    this.rank = '',
    this.status = 'active',
    this.hireDate = '',
    this.photoPath,
    String? createdAt,
    String? updatedAt,
    this.departmentNameStr = '',
    this.staffPositionNameStr = '',
    String fullNameOverride = '',
  })  : _fullNameOverride = fullNameOverride,
        createdAt = createdAt ?? DateTime.now().toIso8601String(),
        updatedAt = updatedAt ?? DateTime.now().toIso8601String();

  String get fullName {
    if (_fullNameOverride.isNotEmpty) return _fullNameOverride;
    final parts = [lastName, firstName, patronymic].where((s) => s.isNotEmpty).toList();
    return parts.isEmpty ? '' : parts.join(' ');
  }

  String get initials {
    final name = fullName;
    if (name.isEmpty) return '';
    final parts = name.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.length == 1) {
      return parts[0].isNotEmpty ? '${parts[0][0]}.' : '';
    }
    final buffer = StringBuffer();
    for (final part in parts) {
      if (part.isNotEmpty) buffer.write('${part[0]}.');
    }
    return buffer.toString();
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'patronymic': patronymic,
        'birth_date': birthDate,
        'address': address,
        'phone': phone,
        'email': email,
        'manager_id': managerId,
        'position_id': positionId,
        'department_id': departmentId,
        'rank': rank,
        'status': status,
        'hire_date': hireDate,
        'photo_path': photoPath,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory Employee.fromMap(Map<String, dynamic> m) => Employee(
        id: m['id'] as int?,
        firstName: m['first_name'] as String? ?? '',
        lastName: m['last_name'] as String? ?? '',
        patronymic: m['patronymic'] as String? ?? '',
        birthDate: m['birth_date'] as String? ?? '',
        address: m['address'] as String? ?? '',
        phone: m['phone'] as String? ?? '',
        email: m['email'] as String? ?? '',
        managerId: m['manager_id'] as int?,
        positionId: m['position_id'] as int? ?? 0,
        departmentId: m['department_id'] as int? ?? 0,
        rank: m['rank'] as String? ?? '',
        status: m['status'] as String? ?? 'active',
        hireDate: m['hire_date'] as String? ?? '',
        photoPath: m['photo_path'] as String?,
        createdAt: m['created_at'] as String?,
        updatedAt: m['updated_at'] as String?,
      );

  Employee copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? patronymic,
    String? birthDate,
    String? address,
    String? phone,
    String? email,
    int? managerId,
    int? positionId,
    int? departmentId,
    String? rank,
    String? status,
    String? hireDate,
    String? photoPath,
    String? departmentNameStr,
    String? staffPositionNameStr,
    String? fullNameOverride,
  }) =>
      Employee(
        id: id ?? this.id,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        patronymic: patronymic ?? this.patronymic,
        birthDate: birthDate ?? this.birthDate,
        address: address ?? this.address,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        managerId: managerId ?? this.managerId,
        positionId: positionId ?? this.positionId,
        departmentId: departmentId ?? this.departmentId,
        rank: rank ?? this.rank,
        status: status ?? this.status,
        hireDate: hireDate ?? this.hireDate,
        photoPath: photoPath ?? this.photoPath,
        createdAt: createdAt,
        updatedAt: DateTime.now().toIso8601String(),
        departmentNameStr: departmentNameStr ?? this.departmentNameStr,
        staffPositionNameStr: staffPositionNameStr ?? this.staffPositionNameStr,
        fullNameOverride: fullNameOverride ?? _fullNameOverride,
      );
}
