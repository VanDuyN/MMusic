import 'package:mmusic/data/models/album.dart';
import 'package:mmusic/data/models/artist.dart';
import 'package:mmusic/data/models/catalogue.dart';
import 'package:mmusic/data/models/music_category.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/core/utils/fold_vietnamese.dart';

/// Finds what in a catalogue contains every word of a query, accents ignored.
/// Songs and albums are found by their artist too.
///
/// Every name is folded once, when first searched, and not again for each
/// letter that is typed.
class CatalogueSearch {
  CatalogueSearch(this.catalogue);

  final Catalogue catalogue;

  late final _artists = _fold<Artist>(catalogue.artists, (item) => item.name);
  late final _categories = _fold<MusicCategory>(
    catalogue.categories,
    (item) => item.name,
  );
  late final _albums = _fold<Album>(
    catalogue.albums,
    (item) => item.name,
    (item) => item.artistName,
  );
  late final _songs = _fold<Song>(
    catalogue.songs,
    (item) => item.name,
    (item) => item.artistName,
  );

  /// Names starting with [query] come first; otherwise the order stays as it
  /// is in the catalogue.
  Catalogue find(String query) {
    final folded = foldVietnamese(query.trim());
    final words = folded.split(RegExp(r'\s+'));

    List<T> matches<T>(List<(T, String)> items) {
      final first = <T>[];
      final others = <T>[];
      for (final (item, text) in items) {
        if (!words.every(text.contains)) continue;
        (text.startsWith(folded) ? first : others).add(item);
      }
      return [...first, ...others];
    }

    return (
      artists: matches(_artists),
      categories: matches(_categories),
      albums: matches(_albums),
      songs: matches(_songs),
    );
  }

  /// Each item with the text it is found by, which starts with its name.
  static List<(T, String)> _fold<T>(
    List<T> items,
    String Function(T) nameOf, [
    String Function(T)? artistOf,
  ]) => [
    for (final item in items)
      (
        item,
        foldVietnamese(
          artistOf == null ? nameOf(item) : '${nameOf(item)} ${artistOf(item)}',
        ),
      ),
  ];
}
