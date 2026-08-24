class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final String? detail;

  ApiException({this.statusCode, required this.message, this.detail});

  @override
  String toString() => 'ApiException($statusCode): $message';

  factory ApiException.fromResponse(int statusCode, String body) {
    String message;
    switch (statusCode) {
      case 400:
        message = 'Неверный запрос';
        break;
      case 401:
        message = 'Не авторизован';
        break;
      case 403:
        message = 'Доступ запрещён';
        break;
      case 404:
        message = 'Не найдено';
        break;
      case 409:
        message = 'Конфликт данных';
        break;
      case 500:
        message = 'Внутренняя ошибка сервера';
        break;
      default:
        message = 'Ошибка сервера ($statusCode)';
    }
    return ApiException(statusCode: statusCode, message: message, detail: body);
  }
}
