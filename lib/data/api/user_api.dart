import 'dart:convert';
import '../dto/user_dto.dart';
import '../../core/api_client.dart';

class UserApi {
  final ApiClient _client;
  UserApi(this._client);

  Future<List<UserResponseDTO>> getAll({String? role}) async {
    final res = await _client.get('/api/users', queryParams: role != null ? {'role': role} : null);
    final list = json.decode(res.body) as List;
    return list.map((e) => UserResponseDTO.fromMap(e)).toList();
  }

  Future<UserResponseDTO> create(UserCreateDTO dto) async {
    final res = await _client.post('/api/users', body: dto.toMap());
    return UserResponseDTO.fromMap(json.decode(res.body));
  }

  Future<void> delete(int id) async {
    await _client.delete('/api/users/$id');
  }

  Future<void> updatePassword(int id, UserPasswordUpdateDTO dto) async {
    await _client.patch('/api/users/$id/password', body: dto.toMap());
  }
}
