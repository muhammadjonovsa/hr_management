class AppValidators {
  static final _dateRegex = RegExp(r'^\d{2}\.\d{2}\.\d{4}$');

  static String? date(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!_dateRegex.hasMatch(value.trim())) return 'КК.ОО.ЙЙЙЙ форматида киритинг';
    final parts = value.split('.');
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return 'Сана хато';
    if (day < 1 || day > 31) return 'Кун хато (1-31)';
    if (month < 1 || month > 12) return 'Ой хато (1-12)';
    if (year < 1900 || year > 2100) return 'Йил хато';
    return null;
  }

  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Майдон мажбурий';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!value.trim().startsWith('+')) return 'Тел рақам + билан бошланиши керак';
    return null;
  }
}
