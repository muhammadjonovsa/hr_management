import 'dart:convert';
import '../dto/employee_dto.dart';
import '../../core/api_client.dart';

class EmployeeApi {
  final ApiClient _client;
  EmployeeApi(this._client);

  Future<List<EmployeeResponseDTO>> getAll() async {
    final res = await _client.get('/api/employees');
    final list = json.decode(res.body) as List;
    return list.map((e) => EmployeeResponseDTO.fromMap(e)).toList();
  }

  Future<EmployeeResponseDTO> create(EmployeeCreateDTO dto) async {
    final res = await _client.post('/api/employees', body: dto.toMap());
    return EmployeeResponseDTO.fromMap(json.decode(res.body));
  }

  Future<EmployeeResponseDTO> update(int id, EmployeeCreateDTO dto) async {
    final res = await _client.put('/api/employees/$id', body: dto.toMap());
    return EmployeeResponseDTO.fromMap(json.decode(res.body));
  }

  Future<void> delete(EmployeeDeleteDTO dto) async {
    await _client.delete('/api/employees', body: dto.toMap());
  }

  Future<List<YoungEmployeeDTO>> getYoung() async {
    final res = await _client.get('/api/employees/young');
    final list = json.decode(res.body) as List;
    return list.map((e) => YoungEmployeeDTO.fromMap(e)).toList();
  }

  Future<List<StaffTableResponseDTO>> getStaffTable() async {
    final res = await _client.get('/api/employees/staff-table');
    final list = json.decode(res.body) as List;
    return list.map((e) => StaffTableResponseDTO.fromMap(e)).toList();
  }

  Future<List<StaffTableResponseDTO>> getStaffTableByDepartment(String deptName) async {
    final res = await _client.get('/api/employees/staff-table/department',
        queryParams: {'departmentName': deptName});
    final list = json.decode(res.body) as List;
    return list.map((e) => StaffTableResponseDTO.fromMap(e)).toList();
  }

  Future<List<EmployeeResponseDTO>> filter({
    String? rank,
    String? departmentName,
    String? staffPositionName,
    int? minExperience,
    int? maxExperience,
  }) async {
    final params = <String, String>{};
    if (rank != null) params['rank'] = rank;
    if (departmentName != null) params['departmentName'] = departmentName;
    if (staffPositionName != null) params['staffPositionName'] = staffPositionName;
    if (minExperience != null) params['minExperience'] = '$minExperience';
    if (maxExperience != null) params['maxExperience'] = '$maxExperience';
    final res = await _client.get('/api/employees/filter', queryParams: params);
    final list = json.decode(res.body) as List;
    return list.map((e) => EmployeeResponseDTO.fromMap(e)).toList();
  }

  Future<List<EmployeeResponseDTO>> filterByAge(int minAge, int maxAge) async {
    final res = await _client.get('/api/employees/filter-age',
        queryParams: {'minAge': '$minAge', 'maxAge': '$maxAge'});
    final list = json.decode(res.body) as List;
    return list.map((e) => EmployeeResponseDTO.fromMap(e)).toList();
  }

  Future<List<ArchiveEmployeeDTO>> getArchive() async {
    final res = await _client.get('/api/employees/archive');
    final list = json.decode(res.body) as List;
    return list.map((e) => ArchiveEmployeeDTO.fromMap(e)).toList();
  }
}
