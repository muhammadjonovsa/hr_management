import 'dart:convert';
import '../dto/punishment_dto.dart';
import '../dto/employee_dto.dart';
import '../../core/api_client.dart';

class PunishmentApi {
  final ApiClient _client;
  PunishmentApi(this._client);

  Future<List<PunishmentResponseDTO>> getAll() async {
    final res = await _client.get('/api/punishments');
    final list = json.decode(res.body) as List;
    return list.map((e) => PunishmentResponseDTO.fromMap(e)).toList();
  }

  Future<PunishmentResponseDTO> create(PunishmentCreateDTO dto) async {
    final res = await _client.post('/api/punishments', body: dto.toMap());
    return PunishmentResponseDTO.fromMap(json.decode(res.body));
  }

  Future<PunishmentResponseDTO> update(int id, PunishmentCreateDTO dto) async {
    final res = await _client.put('/api/punishments/$id', body: dto.toMap());
    return PunishmentResponseDTO.fromMap(json.decode(res.body));
  }

  Future<void> delete(int id) async {
    await _client.delete('/api/punishments/$id');
  }

  Future<List<EmployeeNameDTO>> getEmployees() async {
    final res = await _client.get('/api/punishments/employees');
    final list = json.decode(res.body) as List;
    return list.map((e) => EmployeeNameDTO.fromMap(e)).toList();
  }

  Future<List<PunishmentResponseDTO>> getByEmployeeName(String name) async {
    final res = await _client.get('/api/punishments/employee/name',
        queryParams: {'employeeFullName': name});
    final list = json.decode(res.body) as List;
    return list.map((e) => PunishmentResponseDTO.fromMap(e)).toList();
  }
}
