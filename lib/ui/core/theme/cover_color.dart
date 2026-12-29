import 'package:flutter/material.dart';

/// A background for the item with this [id]: varied between items, but the
/// same one every time it is drawn.
Color coverColor(String id) {
  final sum = id.codeUnits.fold(0, (total, unit) => total * 31 + unit);
  return Colors.primaries[sum.abs() % Colors.primaries.length];
}
