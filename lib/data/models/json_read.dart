/// Tolerant readers for API JSON: a missing or mistyped optional field becomes
/// an empty value instead of a cast error in the middle of a list.
String readString(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value == null ? '' : value.toString();
}

/// Reads a list of ids. A single value is accepted as a one-element list.
List<String> readStringList(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null || value == '') return const [];
  if (value is List) {
    return List.unmodifiable(value.where((e) => e != null).map((e) => '$e'));
  }
  return List.unmodifiable(['$value']);
}

/// An entity without an id cannot be linked or played, so it is rejected.
String readId(Map<String, dynamic> json) {
  final id = readString(json, '_id');
  if (id.isEmpty) throw const FormatException('Entity without _id');
  return id;
}
