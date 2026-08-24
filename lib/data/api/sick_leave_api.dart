import 'dart:convert';
import '../dto/sick_leave_dto.dart';
import '../../core/api_client.dart';

class SickLeaveApi {
  final ApiClient _client;
  SickLeaveApi(this._client);

  Future<List<SickLeaveResponseDTO>> getAll() async {
    final res = await _client.get('/api/sick-leave');
    final list = json.decode(res.body) as List;
    return list.map((e) => SickLeaveResponseDTO.fromMap(e)).toList();
  }

  Future<SickLeaveResponseDTO> create(SickLeaveCreateDTO dto) async {
    final res = await _client.post('/api/sick-leave', body: dto.toMap());
    return SickLeaveResponseDTO.fromMap(json.decode(res.body));
  }

  Future<void> delete(int id) async {
    await _client.delete('/api/sick-leave/$id');
  }

  Future<List<SickLeaveResponseDTO>> getByEmployeeName(String name) async {
    final res = await _client.get('/api/sick-leave/employee/name',
        queryParams: {'employeeFullName': name});
    final list = json.decode(res.body) as List;
    return list.map((e) => SickLeaveResponseDTO.fromMap(e)).toList();
  }

  Future<List<SickLeaveArchiveDTO>> getArchive() async {
    final res = await _client.get('/api/sick-leave/archive');
    final list = json.decode(res.body) as List;
    return list.map((e) => SickLeaveArchiveDTO.fromMap(e)).toList();
  }
}
