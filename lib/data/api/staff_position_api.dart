import 'dart:convert';
import '../dto/staff_position_dto.dart';
import '../../core/api_client.dart';

class StaffPositionApi {
  final ApiClient _client;
  StaffPositionApi(this._client);

  Future<StaffPositionResponseDTO> create(StaffPositionCreateDTO dto) async {
    final res = await _client.post('/api/staff-position', body: dto.toMap());
    return StaffPositionResponseDTO.fromMap(json.decode(res.body));
  }

  Future<List<VacancyResponseDTO>> getVacancies() async {
    final res = await _client.get('/api/staff-position/vacancies');
    final list = json.decode(res.body) as List;
    return list.map((e) => VacancyResponseDTO.fromMap(e)).toList();
  }

  Future<List<VacancyResponseDTO>> getVacanciesByPosition(String positionName) async {
    final res = await _client.get('/api/staff-position/vacancies/position',
        queryParams: {'positionName': positionName});
    final list = json.decode(res.body) as List;
    return list.map((e) => VacancyResponseDTO.fromMap(e)).toList();
  }

  Future<List<VacancyResponseDTO>> getVacanciesByDepartment(String departmentName) async {
    final res = await _client.get('/api/staff-position/vacancies/department',
        queryParams: {'departmentName': departmentName});
    final list = json.decode(res.body) as List;
    return list.map((e) => VacancyResponseDTO.fromMap(e)).toList();
  }

  Future<List<VacancyResponseDTO>> getFullPositions() async {
    final res = await _client.get('/api/staff-position/full');
    final list = json.decode(res.body) as List;
    return list.map((e) => VacancyResponseDTO.fromMap(e)).toList();
  }

  Future<List<VacancyResponseDTO>> getFullPositionsByPosition(String positionName) async {
    final res = await _client.get('/api/staff-position/full/position',
        queryParams: {'positionName': positionName});
    final list = json.decode(res.body) as List;
    return list.map((e) => VacancyResponseDTO.fromMap(e)).toList();
  }

  Future<List<VacancyResponseDTO>> getFullPositionsByDepartment(String departmentName) async {
    final res = await _client.get('/api/staff-position/full/department',
        queryParams: {'departmentName': departmentName});
    final list = json.decode(res.body) as List;
    return list.map((e) => VacancyResponseDTO.fromMap(e)).toList();
  }
}
