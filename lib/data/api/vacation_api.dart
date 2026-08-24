import 'dart:convert';
import '../dto/vacation_dto.dart';
import '../../core/api_client.dart';

class VacationApi {
  final ApiClient _client;
  VacationApi(this._client);

  Future<List<VacationScheduleResponseDTO>> getAll() async {
    final res = await _client.get('/api/vacation-schedule');
    final list = json.decode(res.body) as List;
    return list.map((e) => VacationScheduleResponseDTO.fromMap(e)).toList();
  }

  Future<VacationScheduleResponseDTO> create(VacationScheduleCreateDTO dto) async {
    final res = await _client.post('/api/vacation-schedule', body: dto.toMap());
    return VacationScheduleResponseDTO.fromMap(json.decode(res.body));
  }

  Future<VacationScheduleResponseDTO> update(int id, VacationScheduleCreateDTO dto) async {
    final res = await _client.put('/api/vacation-schedule/$id', body: dto.toMap());
    return VacationScheduleResponseDTO.fromMap(json.decode(res.body));
  }

  Future<void> delete(int id) async {
    await _client.delete('/api/vacation-schedule/$id');
  }

  Future<List<VacationScheduleResponseDTO>> getByDepartment(String departmentName) async {
    final res = await _client.get('/api/vacation-schedule/department',
        queryParams: {'departmentName': departmentName});
    final list = json.decode(res.body) as List;
    return list.map((e) => VacationScheduleResponseDTO.fromMap(e)).toList();
  }

  Future<List<VacationEmployeeDTO>> getCurrentMonth() async {
    final res = await _client.get('/api/vacation-schedule/current-month');
    final list = json.decode(res.body) as List;
    return list.map((e) => VacationEmployeeDTO.fromMap(e)).toList();
  }

  Future<List<VacationScheduleArchiveDTO>> getArchive() async {
    final res = await _client.get('/api/vacation-schedule/archive');
    final list = json.decode(res.body) as List;
    return list.map((e) => VacationScheduleArchiveDTO.fromMap(e)).toList();
  }
}
