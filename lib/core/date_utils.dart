final _ddMmYyyy = RegExp(r'^(\d{2})\.(\d{2})\.(\d{4})$');
final _yyyyMmDd = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

String toApiDate(String value) {
  final v = value.trim();
  final match = _ddMmYyyy.firstMatch(v);
  if (match != null) {
    return '${match.group(3)}-${match.group(2)}-${match.group(1)}';
  }
  return v;
}

String toDisplayDate(String value) {
  final v = value.trim();
  final match = _yyyyMmDd.firstMatch(v);
  if (match != null) {
    return '${match.group(3)}.${match.group(2)}.${match.group(1)}';
  }
  return v;
}
