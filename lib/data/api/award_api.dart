import 'dart:convert';
import '../dto/award_dto.dart';
import '../dto/employee_dto.dart';
import '../../core/api_client.dart';

class AwardApi {
  final ApiClient _client;
  AwardApi(this._client);

  Future<List<AwardResponseDTO>> getAll() async {
    final res = await _client.get('/api/awards');
    final list = json.decode(res.body) as List;
    return list.map((e) => AwardResponseDTO.fromMap(e)).toList();
  }

  Future<AwardResponseDTO> create(AwardCreateDTO dto) async {
    final params = dto.toMap().map((k, v) => MapEntry(k, '$v'));
    final res = await _client.post('/api/awards',
        queryParams: params);
    return AwardResponseDTO.fromMap(json.decode(res.body));
  }

  Future<AwardResponseDTO> update(int id, AwardCreateDTO dto) async {
    final res = await _client.put('/api/awards/$id', body: dto.toMap());
    return AwardResponseDTO.fromMap(json.decode(res.body));
  }

  Future<void> delete(int id) async {
    await _client.delete('/api/awards/$id');
  }

  Future<List<EmployeeNameDTO>> getEmployees() async {
    final res = await _client.get('/api/awards/employees');
    final list = json.decode(res.body) as List;
    return list.map((e) => EmployeeNameDTO.fromMap(e)).toList();
  }

  Future<List<AwardResponseDTO>> getByEmployeeName(String name) async {
    final res = await _client.get('/api/awards/employee/name',
        queryParams: {'employeeName': name});
    final list = json.decode(res.body) as List;
    return list.map((e) => AwardResponseDTO.fromMap(e)).toList();
  }
}
