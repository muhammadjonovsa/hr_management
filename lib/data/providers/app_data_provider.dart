import 'package:flutter/foundation.dart';
import '../models/employee.dart';
import '../models/department.dart';
import '../models/position.dart';
import '../models/award.dart';
import '../models/disciplinary_action.dart';
import '../models/medical_record.dart';
import '../models/vacation.dart';
import '../models/document.dart';
import '../models/pensioner.dart';
import '../api/auth_api.dart';
import '../api/employee_api.dart';
import '../api/department_api.dart';
import '../api/staff_position_api.dart';
import '../api/vacation_api.dart';
import '../api/sick_leave_api.dart';
import '../api/punishment_api.dart';
import '../api/award_api.dart';
import '../api/pensioner_api.dart';
import '../api/document_api.dart';
import '../api/user_api.dart';
import '../dto/auth_dto.dart';
import '../dto/user_dto.dart';
import '../dto/employee_dto.dart';
import '../dto/department_dto.dart';
import '../dto/staff_position_dto.dart';
import '../dto/vacation_dto.dart';
import '../dto/sick_leave_dto.dart';
import '../dto/punishment_dto.dart';
import '../dto/award_dto.dart';
import '../dto/pensioner_dto.dart';
import '../dto/document_dto.dart';
import '../../core/token_storage.dart';
import '../../core/api_exception.dart';

class AppDataProvider extends ChangeNotifier {
  final AuthApi _authApi;
  final EmployeeApi _employeeApi;
  final DepartmentApi _departmentApi;
  final StaffPositionApi _staffPositionApi;
  final VacationApi _vacationApi;
  final SickLeaveApi _sickLeaveApi;
  final PunishmentApi _punishmentApi;
  final AwardApi _awardApi;
  final PensionerApi _pensionerApi;
  final DocumentApi _documentApi;
  final UserApi _userApi;
  final TokenStorage _tokenStorage;

  List<Employee> _employees = [];
  List<Department> _departments = [];
  List<Position> _positions = [];
  List<Award> _awards = [];
  List<DisciplinaryAction> _disciplinaryActions = [];
  List<MedicalRecord> _medicalRecords = [];
  List<Vacation> _vacations = [];
  List<HrDocument> _documents = [];
  List<Pensioner> _pensioners = [];
  bool _loading = true;
  bool _authenticated = false;
  String? _loadError;

  // Backend-specific data
  List<StaffTableResponseDTO> _staffTable = [];
  List<YoungEmployeeDTO> _youngEmployees = [];
  List<ArchiveEmployeeDTO> _archiveEmployees = [];
  List<VacancyResponseDTO> _vacancies = [];
  List<VacancyResponseDTO> _fullPositions = [];
  List<VacationEmployeeDTO> _currentMonthVacations = [];
  List<VacationScheduleArchiveDTO> _vacationArchive = [];
  List<SickLeaveResponseDTO> _sickLeaves = [];
  List<SickLeaveArchiveDTO> _sickLeaveArchive = [];
  List<DocumentResponse> _backendDocuments = [];
  List<UserResponseDTO> _users = [];
  List<EmployeeNameDTO> _punishmentEmployees = [];
  List<EmployeeNameDTO> _awardEmployees = [];

  AppDataProvider({
    required AuthApi authApi,
    required EmployeeApi employeeApi,
    required DepartmentApi departmentApi,
    required StaffPositionApi staffPositionApi,
    required VacationApi vacationApi,
    required SickLeaveApi sickLeaveApi,
    required PunishmentApi punishmentApi,
    required AwardApi awardApi,
    required PensionerApi pensionerApi,
    required DocumentApi documentApi,
    required UserApi userApi,
    required TokenStorage tokenStorage,
  })  : _authApi = authApi,
        _employeeApi = employeeApi,
        _departmentApi = departmentApi,
        _staffPositionApi = staffPositionApi,
        _vacationApi = vacationApi,
        _sickLeaveApi = sickLeaveApi,
        _punishmentApi = punishmentApi,
        _awardApi = awardApi,
        _pensionerApi = pensionerApi,
        _documentApi = documentApi,
        _userApi = userApi,
        _tokenStorage = tokenStorage;

  // Getters
  List<Employee> get employees => _employees;
  List<Department> get departments => _departments;
  List<Position> get positions => _positions;
  List<Position> get vacantPositions => _vacancies
      .where((v) => v.vacantSlots > 0)
      .map((vp) => Position(
            name: vp.positionName,
            departmentId: _departments
                .where((d) => d.name == vp.departmentName)
                .firstOrNull?.id ?? 0,
            totalSlots: vp.totalSlots,
            occupiedSlots: vp.occupiedSlots,
          ))
      .toList();
  List<Award> get awards => _awards;
  List<DisciplinaryAction> get disciplinaryActions => _disciplinaryActions;
  List<MedicalRecord> get medicalRecords => _medicalRecords;
  List<Vacation> get vacations => _vacations;
  List<HrDocument> get documents => _documents;
  List<Pensioner> get pensioners => _pensioners;
  bool get loading => _loading;
  bool get authenticated => _authenticated;
  String? get loadError => _loadError;
  List<StaffTableResponseDTO> get staffTable => _staffTable;
  List<YoungEmployeeDTO> get youngEmployees => _youngEmployees;
  List<ArchiveEmployeeDTO> get archiveEmployees => _archiveEmployees;
  List<VacancyResponseDTO> get vacancies => _vacancies;
  List<VacancyResponseDTO> get fullPositions => _fullPositions;
  /// Positions for the add-employee Лавозим picker: the full staff table merged
  /// with the vacancy list (deduplicated), so newly created vacancies always
  /// show up by name.
  List<VacancyResponseDTO> get availablePositions {
    final seen = <String>{};
    return [..._fullPositions, ..._vacancies].where((p) {
      final name = p.positionName.trim().toLowerCase();
      if (name.isEmpty) return false;
      return seen.add('$name|${p.departmentName.trim().toLowerCase()}');
    }).toList();
  }
  List<VacationEmployeeDTO> get currentMonthVacations => _currentMonthVacations;
  List<VacationScheduleArchiveDTO> get vacationArchive => _vacationArchive;
  List<SickLeaveResponseDTO> get sickLeaves => _sickLeaves;
  List<SickLeaveArchiveDTO> get sickLeaveArchive => _sickLeaveArchive;
  List<DocumentResponse> get backendDocuments => _backendDocuments;
  List<UserResponseDTO> get users => _users;
  List<EmployeeNameDTO> get punishmentEmployees => _punishmentEmployees;
  List<EmployeeNameDTO> get awardEmployees => _awardEmployees;

  String departmentName(int? id) => id != null
      ? _departments.where((d) => d.id == id).firstOrNull?.name ?? ''
      : '';
  String departmentNameStr(Employee emp) => emp.departmentNameStr;
  String staffPositionNameStr(Employee emp) => emp.staffPositionNameStr;
  String positionName(int? id) => id != null
      ? _positions.where((p) => p.id == id).firstOrNull?.name ?? ''
      : '';
  String employeeName(int? id) => id != null
      ? _employees.where((e) => e.id == id).firstOrNull?.fullName ?? ''
      : '';

  // ═══════════════════════════════════════════
  // AUTH
  // ═══════════════════════════════════════════

  Future<bool> tryAutoLogin() async {
    if (!_tokenStorage.hasTokens) return false;
    if (_tokenStorage.isTokenExpired) {
      final refreshT = _tokenStorage.refreshToken;
      if (refreshT == null) {
        await _tokenStorage.clearTokens();
        return false;
      }
      try {
        final res = await _authApi.refresh(refreshT);
        await _tokenStorage.saveTokens(
          accessToken: res.accessToken,
          refreshToken: res.refreshToken,
        );
      } catch (_) {
        await _tokenStorage.clearTokens();
        return false;
      }
    }
    _authenticated = true;
    notifyListeners();
    return true;
  }

  Future<void> login({required String email, required String password}) async {
    final res = await _authApi.login(LoginRequest(email: email, password: password));
    await _tokenStorage.saveTokens(
      accessToken: res.accessToken,
      refreshToken: res.refreshToken,
    );
    _authenticated = true;
    notifyListeners();
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final res = await _authApi.register(
        LoginRequest(fullName: fullName, email: email, password: password));
    await _tokenStorage.saveTokens(
      accessToken: res.accessToken,
      refreshToken: res.refreshToken,
    );
    _authenticated = true;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await _authApi.logout();
    } catch (_) {}
    await _tokenStorage.clearTokens();
    _authenticated = false;
    _clearAll();
    notifyListeners();
  }

  void _clearAll() {
    _employees = [];
    _departments = [];
    _positions = [];
    _awards = [];
    _disciplinaryActions = [];
    _medicalRecords = [];
    _vacations = [];
    _documents = [];
    _pensioners = [];
    _staffTable = [];
    _youngEmployees = [];
    _archiveEmployees = [];
    _vacancies = [];
    _fullPositions = [];
    _currentMonthVacations = [];
    _vacationArchive = [];
    _sickLeaves = [];
    _sickLeaveArchive = [];
    _backendDocuments = [];
    _users = [];
    _punishmentEmployees = [];
    _awardEmployees = [];
    _loadError = null;
  }

  void clearLoadError() {
    _loadError = null;
    notifyListeners();
  }

  // ═══════════════════════════════════════════
  // LOAD ALL
  // ═══════════════════════════════════════════

  Future<void> loadAll() async {
    _loading = true;
    _loadError = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _employeeApi.getAll(),
        _departmentApi.getAll(),
        _staffPositionApi.getFullPositions(),
        _awardApi.getAll(),
        _punishmentApi.getAll(),
        _sickLeaveApi.getAll(),
        _vacationApi.getAll(),
        _employeeApi.getYoung(),
        _pensionerApi.getAll(),
        _employeeApi.getArchive(),
        _staffPositionApi.getVacancies(),
      ]);
      _employees = (results[0] as List<EmployeeResponseDTO>)
          .map(_mapEmployeeFromDTO)
          .toList();
      _departments = (results[1] as List<DepartmentResponseDTO>)
          .map((d) => Department(id: d.id, name: d.name))
          .toList();
      final fullPositions = results[2] as List<VacancyResponseDTO>;
      _vacancies = results[10] as List<VacancyResponseDTO>;
      final seen = <String>{};
      final allPositions = <VacancyResponseDTO>[...fullPositions, ..._vacancies];
      _positions = allPositions.where((vp) {
        return seen.add('${vp.positionName}|${vp.departmentName}');
      }).map((vp) => Position(
        name: vp.positionName,
        departmentId: _departments
            .where((d) => d.name == vp.departmentName)
            .firstOrNull?.id ?? 0,
        totalSlots: vp.totalSlots,
        occupiedSlots: vp.occupiedSlots,
      )).toList();
      _awards = (results[3] as List<AwardResponseDTO>)
          .map(_mapAwardFromDTO)
          .toList();
      _disciplinaryActions = (results[4] as List<PunishmentResponseDTO>)
          .map(_mapPunishmentFromDTO)
          .toList();
      _medicalRecords = (results[5] as List<SickLeaveResponseDTO>)
          .map(_mapSickLeaveToMedical)
          .toList();
      _vacations = (results[6] as List<VacationScheduleResponseDTO>)
          .map(_mapVacationFromDTO)
          .toList();
      _youngEmployees = results[7] as List<YoungEmployeeDTO>;
      _pensioners = (results[8] as List<PensionerResponseDTO>)
          .map(_mapPensionerFromDTO)
          .toList();
      _archiveEmployees = results[9] as List<ArchiveEmployeeDTO>;
    } catch (e) {
      debugPrint('Error loading data: $e');
      if (e is ApiException && e.statusCode == 401) {
        _loadError = 'Сессия истеъмолга яроқсиз. Қайта киринг.';
      } else if (e is ApiException && e.statusCode == 403) {
        _loadError =
            'Доступ запрещён: учётная запись не имеет прав администратора.';
      } else if (e is ApiException) {
        _loadError = e.message;
      } else {
        _loadError = 'Данные не загрузились: $e';
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ═══════════════════════════════════════════
  // EMPLOYEES
  // ═══════════════════════════════════════════

  Future<void> createEmployee(EmployeeCreateDTO dto) async {
    await _employeeApi.create(dto);
    // A failed list-refresh must not turn a successful create into an error.
    try {
      await refreshEmployees();
    } catch (e) {
      debugPrint('createEmployee: list refresh after create failed: $e');
    }
  }

  Future<void> updateEmployee(int id, EmployeeCreateDTO dto) async {
    await _employeeApi.update(id, dto);
    try {
      await refreshEmployees();
    } catch (e) {
      debugPrint('updateEmployee: list refresh after update failed: $e');
    }
  }

  Future<void> deleteEmployee(EmployeeDeleteDTO dto) async {
    await _employeeApi.delete(dto);
    try {
      await refreshEmployees();
    } catch (e) {
      debugPrint('deleteEmployee: list refresh after delete failed: $e');
    }
  }

  Future<void> refreshEmployees() async {
    final list = await _employeeApi.getAll();
    _employees = list.map(_mapEmployeeFromDTO).toList();
    notifyListeners();
  }

  Future<void> loadStaffTable({String? departmentName}) async {
    if (departmentName != null) {
      _staffTable = await _employeeApi.getStaffTableByDepartment(departmentName);
    } else {
      _staffTable = await _employeeApi.getStaffTable();
    }
    notifyListeners();
  }

  Future<void> loadYoungEmployees() async {
    _youngEmployees = await _employeeApi.getYoung();
    notifyListeners();
  }

  Future<void> loadArchiveEmployees() async {
    _archiveEmployees = await _employeeApi.getArchive();
    notifyListeners();
  }

  Future<List<EmployeeResponseDTO>> filterEmployees({
    String? rank,
    String? departmentName,
    String? staffPositionName,
    int? minExperience,
    int? maxExperience,
  }) async {
    return _employeeApi.filter(
      rank: rank,
      departmentName: departmentName,
      staffPositionName: staffPositionName,
      minExperience: minExperience,
      maxExperience: maxExperience,
    );
  }

  Future<List<EmployeeResponseDTO>> filterEmployeesByAge(int minAge, int maxAge) async {
    return _employeeApi.filterByAge(minAge, maxAge);
  }

  // ═══════════════════════════════════════════
  // DEPARTMENTS
  // ═══════════════════════════════════════════

  Future<void> createDepartment(String name) async {
    await _departmentApi.create(DepartmentResponseDTO(name: name));
    await refreshDepartments();
  }

  Future<void> deleteDepartment(int id) async {
    await _departmentApi.delete(id);
    await refreshDepartments();
  }

  Future<void> refreshDepartments() async {
    final list = await _departmentApi.getAll();
    _departments = list.map((d) => Department(id: d.id, name: d.name)).toList();
    notifyListeners();
  }

  // ═══════════════════════════════════════════
  // STAFF POSITIONS
  // ═══════════════════════════════════════════

  Future<void> createStaffPosition(StaffPositionCreateDTO dto) async {
    await _staffPositionApi.create(dto);
    await loadFullPositions();
  }

  Future<void> loadVacancies({String? departmentName, String? positionName}) async {
    if (departmentName != null) {
      _vacancies = await _staffPositionApi.getVacanciesByDepartment(departmentName);
    } else if (positionName != null) {
      _vacancies = await _staffPositionApi.getVacanciesByPosition(positionName);
    } else {
      _vacancies = await _staffPositionApi.getVacancies();
    }
    notifyListeners();
  }

  Future<void> loadFullPositions({String? departmentName, String? positionName}) async {
    if (departmentName != null) {
      _fullPositions = await _staffPositionApi.getFullPositionsByDepartment(departmentName);
    } else if (positionName != null) {
      _fullPositions = await _staffPositionApi.getFullPositionsByPosition(positionName);
    } else {
      _fullPositions = await _staffPositionApi.getFullPositions();
    }
    notifyListeners();
  }

  // ═══════════════════════════════════════════
  // VACATIONS
  // ═══════════════════════════════════════════

  Future<void> createVacation(VacationScheduleCreateDTO dto) async {
    await _vacationApi.create(dto);
    await refreshVacations();
  }

  Future<void> updateVacation(int id, VacationScheduleCreateDTO dto) async {
    await _vacationApi.update(id, dto);
    await refreshVacations();
  }

  Future<void> deleteVacation(int id) async {
    await _vacationApi.delete(id);
    await refreshVacations();
  }

  Future<void> refreshVacations() async {
    final list = await _vacationApi.getAll();
    _vacations = list.map(_mapVacationFromDTO).toList();
    notifyListeners();
  }

  Future<void> loadVacationsByDepartment(String departmentName) async {
    final list = await _vacationApi.getByDepartment(departmentName);
    _vacations = list.map(_mapVacationFromDTO).toList();
    notifyListeners();
  }

  Future<void> loadCurrentMonthVacations() async {
    _currentMonthVacations = await _vacationApi.getCurrentMonth();
    notifyListeners();
  }

  Future<void> loadVacationArchive() async {
    _vacationArchive = await _vacationApi.getArchive();
    notifyListeners();
  }

  // ═══════════════════════════════════════════
  // SICK LEAVE
  // ═══════════════════════════════════════════

  Future<void> loadSickLeaves() async {
    _sickLeaves = await _sickLeaveApi.getAll();
    _medicalRecords = _sickLeaves.map(_mapSickLeaveToMedical).toList();
    notifyListeners();
  }

  Future<void> createSickLeave(SickLeaveCreateDTO dto) async {
    await _sickLeaveApi.create(dto);
    await loadSickLeaves();
  }

  Future<void> deleteSickLeave(int id) async {
    await _sickLeaveApi.delete(id);
    await loadSickLeaves();
  }

  Future<void> searchSickLeaveByName(String name) async {
    _sickLeaves = await _sickLeaveApi.getByEmployeeName(name);
    _medicalRecords = _sickLeaves.map(_mapSickLeaveToMedical).toList();
    notifyListeners();
  }

  Future<void> loadSickLeaveArchive() async {
    _sickLeaveArchive = await _sickLeaveApi.getArchive();
    notifyListeners();
  }

  // ═══════════════════════════════════════════
  // PUNISHMENTS (Disciplinary)
  // ═══════════════════════════════════════════

  Future<void> refreshDisciplinary() async {
    final list = await _punishmentApi.getAll();
    _disciplinaryActions = list.map(_mapPunishmentFromDTO).toList();
    notifyListeners();
  }

  Future<void> createPunishment(PunishmentCreateDTO dto) async {
    await _punishmentApi.create(dto);
    await refreshDisciplinary();
  }

  Future<void> updatePunishment(int id, PunishmentCreateDTO dto) async {
    await _punishmentApi.update(id, dto);
    await refreshDisciplinary();
  }

  Future<void> deletePunishment(int id) async {
    await _punishmentApi.delete(id);
    await refreshDisciplinary();
  }

  Future<void> loadPunishmentEmployees() async {
    _punishmentEmployees = await _punishmentApi.getEmployees();
    notifyListeners();
  }

  Future<void> searchPunishmentByName(String name) async {
    final list = await _punishmentApi.getByEmployeeName(name);
    _disciplinaryActions = list.map(_mapPunishmentFromDTO).toList();
    notifyListeners();
  }

  // ═══════════════════════════════════════════
  // AWARDS
  // ═══════════════════════════════════════════

  Future<void> refreshAwards() async {
    final list = await _awardApi.getAll();
    _awards = list.map(_mapAwardFromDTO).toList();
    notifyListeners();
  }

  Future<void> createAward(AwardCreateDTO dto) async {
    await _awardApi.create(dto);
    await refreshAwards();
  }

  Future<void> updateAward(int id, AwardCreateDTO dto) async {
    await _awardApi.update(id, dto);
    await refreshAwards();
  }

  Future<void> deleteAward(int id) async {
    await _awardApi.delete(id);
    await refreshAwards();
  }

  Future<void> loadAwardEmployees() async {
    _awardEmployees = await _awardApi.getEmployees();
    notifyListeners();
  }

  Future<void> searchAwardByName(String name) async {
    final list = await _awardApi.getByEmployeeName(name);
    _awards = list.map(_mapAwardFromDTO).toList();
    notifyListeners();
  }

  // ═══════════════════════════════════════════
  // PENSIONERS
  // ═══════════════════════════════════════════

  Future<void> createPensioner(PensionerCreateDTO dto) async {
    await _pensionerApi.create(dto);
    await refreshPensioners();
  }

  Future<void> deletePensioner(int id) async {
    await _pensionerApi.delete(id);
    await refreshPensioners();
  }

  Future<void> refreshPensioners() async {
    final list = await _pensionerApi.getAll();
    _pensioners = list.map(_mapPensionerFromDTO).toList();
    notifyListeners();
  }

  Future<void> loadPensionersByDepartment(String deptName) async {
    final list = await _pensionerApi.getByDepartment(deptName);
    _pensioners = list.map(_mapPensionerFromDTO).toList();
    notifyListeners();
  }

  // ═══════════════════════════════════════════
  // DOCUMENTS
  // ═══════════════════════════════════════════

  Future<int> countDocuments(int employeeId) async {
    return _documentApi.countDocuments(employeeId);
  }

  Future<void> loadDocuments(int employeeId) async {
    _backendDocuments = [];
    notifyListeners();
    _backendDocuments = await _documentApi.getEmployeeDocuments(employeeId);
    notifyListeners();
  }

  Future<void> uploadDocument(int employeeId, String type, String filePath) async {
    await _documentApi.upload(employeeId, type, filePath);
  }

  Future<String> downloadDocument(int documentId) async {
    return _documentApi.download(documentId);
  }

  Future<void> searchDocuments(String firstName) async {
    _backendDocuments = await _documentApi.searchByName(firstName);
    notifyListeners();
  }

  Future<void> filterDocuments(int employeeId, String type) async {
    final doc = await _documentApi.filterByType(employeeId, type);
    _backendDocuments = [doc];
    notifyListeners();
  }

  // ═══════════════════════════════════════════
  // USERS
  // ═══════════════════════════════════════════

  Future<void> loadUsers({String? role}) async {
    _users = await _userApi.getAll(role: role);
    notifyListeners();
  }

  Future<void> createUser(UserCreateDTO dto) async {
    await _userApi.create(dto);
    await loadUsers();
  }

  Future<void> deleteUser(int id) async {
    await _userApi.delete(id);
    await loadUsers();
  }

  Future<void> updatePassword(int id, UserPasswordUpdateDTO dto) async {
    await _userApi.updatePassword(id, dto);
  }

  // ═══════════════════════════════════════════
  // STATS
  // ═══════════════════════════════════════════

  int employeeCount({String? status}) => status == null
      ? _employees.length
      : _employees.where((e) => e.status == status).length;

  int activeDisciplinaryCount() =>
      _disciplinaryActions.where((d) => d.status == 'active').length;

  int pendingVacationCount() =>
      _vacations.where((v) => v.status == 'pending').length;

  // ═══════════════════════════════════════════
  // DTO → MODEL MAPPERS
  // ═══════════════════════════════════════════

  Employee _mapEmployeeFromDTO(EmployeeResponseDTO dto) => Employee(
        id: dto.id,
        firstName: dto.fullName,
        lastName: '',
        patronymic: '',
        birthDate: dto.birthDate,
        address: dto.address,
        phone: dto.phone,
        rank: dto.rank,
        hireDate: dto.employmentDate,
        departmentNameStr: dto.departmentName,
        staffPositionNameStr: dto.staffPositionName,
        fullNameOverride: dto.fullName,
      );

  Award _mapAwardFromDTO(AwardResponseDTO dto) => Award(
        id: dto.id,
        employeeId: 0,
        type: dto.awardType,
        description: '${dto.awardCount}',
        date: dto.awardDate,
        employeeNameDisplay: dto.employeeName,
      );

  DisciplinaryAction _mapPunishmentFromDTO(PunishmentResponseDTO dto) =>
      DisciplinaryAction(
        id: dto.id,
        employeeId: 0,
        type: dto.punishmentType,
        description: '${dto.punishmentCount}',
        date: dto.punishmentDate,
        status: 'active',
        employeeNameDisplay: dto.employeeFullName,
      );

  Vacation _mapVacationFromDTO(VacationScheduleResponseDTO dto) => Vacation(
        id: dto.id,
        employeeId: 0,
        startDate: dto.vacationMonth,
        endDate: '',
        type: 'annual',
        status: 'approved',
        employeeNameDisplay: dto.employeeFullName,
        departmentNameDisplay: dto.departmentName,
      );

  Pensioner _mapPensionerFromDTO(PensionerResponseDTO dto) => Pensioner(
        id: dto.id,
        employeeId: 0,
        pensionDate: dto.retirementDate,
        reason: dto.retirementReason,
        notes: dto.phoneNumber,
        fullNameDisplay: dto.fullName,
        birthDateDisplay: dto.birthDate,
        departmentNameDisplay: dto.departmentName,
        phoneNumberDisplay: dto.phoneNumber,
      );

  MedicalRecord _mapSickLeaveToMedical(SickLeaveResponseDTO dto) {
    final resolved = SickLeaveResponseDTO.resolveServerSwap(
      employeeFullName: dto.employeeFullName,
      diseaseName: dto.diseaseName,
      knownEmployeeNames: _employees.map((e) => e.fullName).toSet(),
    );
    return MedicalRecord(
      id: dto.id,
      employeeId: 0,
      diagnosis: resolved.diseaseName,
      startDate: dto.startDate,
      endDate: dto.endDate,
      notes: '${dto.days} кун',
      employeeNameDisplay: resolved.employeeFullName,
    );
  }
}
