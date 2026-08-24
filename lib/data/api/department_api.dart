import 'dart:convert';
import '../dto/department_dto.dart';
import '../../core/api_client.dart';

class DepartmentApi {
  final ApiClient _client;
  DepartmentApi(this._client);

  Future<List<DepartmentResponseDTO>> getAll() async {
    final res = await _client.get('/api/department');
    final list = json.decode(res.body) as List;
    return list.map((e) => DepartmentResponseDTO.fromMap(e)).toList();
  }

  Future<DepartmentResponseDTO> create(DepartmentResponseDTO dto) async {
    final res = await _client.post('/api/department', body: dto.toMap());
    return DepartmentResponseDTO.fromMap(json.decode(res.body));
  }

  Future<void> delete(int id) async {
    await _client.delete('/api/department/$id');
  }
}
