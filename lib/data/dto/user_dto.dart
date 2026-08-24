class UserResponseDTO {
  final int? id;
  final String fullName;
  final String role;

  UserResponseDTO({this.id, required this.fullName, required this.role});

  factory UserResponseDTO.fromMap(Map<String, dynamic> m) => UserResponseDTO(
        id: m['id'] as int?,
        fullName: m['fullName'] as String? ?? '',
        role: m['role'] as String? ?? 'USER',
      );
}

class UserCreateDTO {
  final String fullName;
  final String email;
  final String password;
  final String role;

  UserCreateDTO({
    required this.fullName,
    required this.email,
    required this.password,
    required this.role,
  });

  Map<String, dynamic> toMap() => {
        'fullName': fullName,
        'email': email,
        'password': password,
        'role': role,
      };
}

class UserPasswordUpdateDTO {
  final String oldPassword;
  final String newPassword;

  UserPasswordUpdateDTO({required this.oldPassword, required this.newPassword});

  Map<String, dynamic> toMap() => {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      };
}
