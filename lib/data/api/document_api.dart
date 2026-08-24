import 'dart:convert';
import '../dto/document_dto.dart';
import '../../core/api_client.dart';

class DocumentApi {
  final ApiClient _client;
  DocumentApi(this._client);

  Future<List<DocumentResponse>> getEmployeeDocuments(int employeeId) async {
    final res = await _client.get('/api/documents/employee/$employeeId');
    final list = json.decode(res.body) as List;
    return list.map((e) => DocumentResponse.fromMap(e)).toList();
  }

  Future<int> countDocuments(int employeeId) async {
    final res = await _client.get('/api/documents/count/$employeeId');
    return int.tryParse(res.body) ?? 0;
  }

  Future<List<DocumentResponse>> searchByName(String firstName) async {
    final res = await _client.get('/api/documents/search',
        queryParams: {'firstName': firstName});
    final list = json.decode(res.body) as List;
    return list.map((e) => DocumentResponse.fromMap(e)).toList();
  }

  Future<DocumentResponse> filterByType(int employeeId, String type) async {
    final res = await _client.get('/api/documents/filter',
        queryParams: {'employeeId': '$employeeId', 'type': type});
    return DocumentResponse.fromMap(json.decode(res.body));
  }

  Future<void> upload(int employeeId, String type, String filePath) async {
    await _client.uploadFile('/api/documents/upload', filePath,
        queryParams: {'employeeId': '$employeeId', 'type': type});
  }

  Future<void> replace(int documentId, String filePath) async {
    await _client.replaceFile('/api/documents/$documentId', filePath);
  }

  Future<String> download(int documentId) async {
    return _client.downloadFile('/api/documents/download/$documentId');
  }
}
