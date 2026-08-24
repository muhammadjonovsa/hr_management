const List<MapEntry<String, String>> kRankOptions = [
  MapEntry('KICHIK_SERJANT', 'Кичик сержант'),
  MapEntry('SERJANT', 'Сержант'),
  MapEntry('KATTA_SERJANT', 'Катта сержант'),
  MapEntry('LEYTENANT', 'Лейтенант'),
  MapEntry('KATTA_LEYTENANT', 'Катта лейтенант'),
  MapEntry('KAPITAN', 'Капитан'),
  MapEntry('MAYOR', 'Майор'),
  MapEntry('PODPOLKOVNIK', 'Подполковник'),
  MapEntry('POLKOVNIK', 'Полковник'),
];

String rankDisplay(String value) {
  if (value.isEmpty) return '';
  for (final e in kRankOptions) {
    if (e.key == value) return e.value;
  }
  return value;
}

String rankKey(String value) {
  for (final e in kRankOptions) {
    if (e.key == value || e.value == value) return e.key;
  }
  return '';
}

/// Ascending index of a rank in the official hierarchy (lowest = 0).
/// Returns -1 for unknown/empty ranks.
int rankOrder(String value) {
  for (var i = 0; i < kRankOptions.length; i++) {
    if (kRankOptions[i].key == value) return i;
  }
  return -1;
}
