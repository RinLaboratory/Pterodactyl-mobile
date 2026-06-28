typedef JsonMap = Map<String, Object?>;

JsonMap asJsonMap(Object? value) {
  if (value is Map<String, Object?>) return value;
  if (value is Map) return Map<String, Object?>.from(value);
  return <String, Object?>{};
}

List<Object?> asJsonList(Object? value) {
  if (value is List<Object?>) return value;
  if (value is List) return List<Object?>.from(value);
  return <Object?>[];
}

JsonMap fractalAttributes(Object? value) {
  final map = asJsonMap(value);
  final data = asJsonMap(map['data']);
  final source = data.isNotEmpty ? data : map;
  return asJsonMap(source['attributes']);
}

List<T> fractalList<T>(Object? value, T Function(JsonMap attributes) parse) {
  final map = asJsonMap(value);
  return asJsonList(map['data'])
      .map(asJsonMap)
      .map((item) => parse(asJsonMap(item['attributes'])))
      .toList();
}

DateTime? parseDate(Object? value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

int intValue(Object? value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double doubleValue(Object? value, [double fallback = 0]) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

bool boolValue(Object? value, [bool fallback = false]) {
  if (value is bool) return value;
  final text = value?.toString().toLowerCase();
  if (text == 'true' || text == '1') return true;
  if (text == 'false' || text == '0') return false;
  return fallback;
}
