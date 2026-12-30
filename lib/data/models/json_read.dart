/// Tolerant readers for API JSON, used in `@JsonKey(fromJson: ...)`: a mistyped
/// optional field becomes an empty value instead of a cast error in the middle
/// of a list.
String readString(Object? value) => value == null ? '' : '$value';

String? readOptionalString(Object? value) =>
    value == null || value == '' ? null : '$value';

int readCount(Object? value) =>
    value is num && value.isFinite ? value.toInt() : 0;

/// Reads a list of ids. A single value is accepted as a one-element list.
List<String> readStringList(Object? value) => switch (value) {
  null || '' => const [],
  final List<dynamic> items => [
    for (final item in items)
      if (item != null) '$item',
  ],
  _ => ['$value'],
};

/// An entity without an id cannot be linked or played, so it is rejected.
String readId(Object? value) {
  final id = readString(value);
  if (id.isEmpty) throw const FormatException('Entity without _id');
  return id;
}
