import 'package:mmusic/data/search/fold_vietnamese.dart';

/// Finds which of [items] have every word of a query in their text, accents
/// ignored. The backend searches songs by the same rule.
///
/// Every text is folded once, when first searched, and not again for each
/// letter that is typed.
class NameIndex<T> {
  NameIndex(this.items, this._textOf);

  /// Later words are ignored, as they are by the backend.
  static const maxWords = 8;

  final List<T> items;

  /// Has to start with the name of the item; the name of its artist may follow.
  final String Function(T) _textOf;

  late final _folded = [
    for (final item in items) (item, foldVietnamese(_textOf(item))),
  ];

  /// Texts that start with [query] come first; otherwise the order stays.
  List<T> find(String query) {
    final folded = foldVietnamese(query.trim());
    final words = folded.split(RegExp(r'\s+')).toSet().take(maxWords).toList();
    final first = <T>[];
    final others = <T>[];
    for (final (item, text) in _folded) {
      if (!words.every(text.contains)) continue;
      (text.startsWith(folded) ? first : others).add(item);
    }
    return [...first, ...others];
  }
}
