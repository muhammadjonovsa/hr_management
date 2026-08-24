import 'package:flutter_test/flutter_test.dart';
import 'package:hr_management/data/dto/sick_leave_dto.dart';

void main() {
  group('SickLeaveResponseDTO.resolveServerSwap', () {
    const knownEmployees = {'Aliyev Alisher Baxtiyor o\'g\'li', 'Gripp Petrov'};

    test('swaps fields when the server stored them reversed', () {
      final result = SickLeaveResponseDTO.resolveServerSwap(
        employeeFullName: 'Gripp',
        diseaseName: 'Aliyev Alisher Baxtiyor o\'g\'li',
        knownEmployeeNames: knownEmployees,
      );
      expect(result.employeeFullName, 'Aliyev Alisher Baxtiyor o\'g\'li');
      expect(result.diseaseName, 'Gripp');
    });

    test('leaves fields untouched when the employee name matches', () {
      final result = SickLeaveResponseDTO.resolveServerSwap(
        employeeFullName: 'Aliyev Alisher Baxtiyor o\'g\'li',
        diseaseName: 'Gripp',
        knownEmployeeNames: knownEmployees,
      );
      expect(result.employeeFullName, 'Aliyev Alisher Baxtiyor o\'g\'li');
      expect(result.diseaseName, 'Gripp');
    });

    test('leaves fields untouched when the employee list is empty', () {
      final result = SickLeaveResponseDTO.resolveServerSwap(
        employeeFullName: 'Gripp',
        diseaseName: 'Aliyev Alisher Baxtiyor o\'g\'li',
        knownEmployeeNames: const <String>{},
      );
      expect(result.employeeFullName, 'Gripp');
      expect(result.diseaseName, 'Aliyev Alisher Baxtiyor o\'g\'li');
    });

    test('leaves fields untouched when no known employee is involved', () {
      final result = SickLeaveResponseDTO.resolveServerSwap(
        employeeFullName: 'Unknown Person',
        diseaseName: 'Unknown Disease',
        knownEmployeeNames: knownEmployees,
      );
      expect(result.employeeFullName, 'Unknown Person');
      expect(result.diseaseName, 'Unknown Disease');
    });

    test('fromMap parses a swappable payload', () {
      final dto = SickLeaveResponseDTO.fromMap({
        'id': 1,
        'employeeFullName': 'Gripp',
        'days': 6,
        'startDate': '2025-11-10',
        'endDate': '2025-11-15',
        'diseaseName': 'Aliyev Alisher Baxtiyor o\'g\'li',
      });
      final result = SickLeaveResponseDTO.resolveServerSwap(
        employeeFullName: dto.employeeFullName,
        diseaseName: dto.diseaseName,
        knownEmployeeNames: knownEmployees,
      );
      expect(result.employeeFullName, 'Aliyev Alisher Baxtiyor o\'g\'li');
      expect(result.diseaseName, 'Gripp');
    });
  });
}
