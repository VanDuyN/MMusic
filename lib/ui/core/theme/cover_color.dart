import 'dart:ui';

/// Dark enough for white text: 5 to 1 or more.
const coverColors = [
  Color(0xff8e2f4f),
  Color(0xff7a3b12),
  Color(0xff5b4b00),
  Color(0xff2f5d34),
  Color(0xff0a5f6e),
  Color(0xff2c4a8a),
  Color(0xff5a3a8e),
  Color(0xff7b2d6b),
];

/// A background for the item with this [id]: varied between items, but the
/// same one every time it is drawn.
Color coverColor(String id) {
  final sum = id.codeUnits.fold(0, (total, unit) => total * 31 + unit);
  return coverColors[sum.abs() % coverColors.length];
}
