import 'dart:convert';
import '../dto/pensioner_dto.dart';
import '../../core/api_client.dart';

class PensionerApi {
  final ApiClient _client;
  PensionerApi(this._client);

  Future<List<PensionerResponseDTO>> getAll() async {
    final res = await _client.get('/api/pensioners');
    final list = json.decode(res.body) as List;
    return list.map((e) => PensionerResponseDTO.fromMap(e)).toList();
  }

  Future<PensionerResponseDTO> create(PensionerCreateDTO dto) async {
    final res = await _client.post('/api/pensioners', body: dto.toMap());
    return PensionerResponseDTO.fromMap(json.decode(res.body));
  }

  Future<void> delete(int id) async {
    await _client.delete('/api/pensioners/$id');
  }

  Future<List<PensionerResponseDTO>> getByDepartment(String departmentName) async {
    final res = await _client.get('/api/pensioners/department',
        queryParams: {'departmentName': departmentName});
    final list = json.decode(res.body) as List;
    return list.map((e) => PensionerResponseDTO.fromMap(e)).toList();
  }
}
