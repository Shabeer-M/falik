T readField<T>(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is T) return value;
  throw FormatException('Expected "$key" to be $T, got ${value.runtimeType}');
}
