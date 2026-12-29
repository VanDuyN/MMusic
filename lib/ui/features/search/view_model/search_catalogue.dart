import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/ui/core/utils/fold_vietnamese.dart';

/// What in [catalogue] contains every word of [query], accents ignored. Songs
/// and albums are found by their artist too. Names starting with the query
/// come first; otherwise the order stays as it was.
Catalogue searchCatalogue(Catalogue catalogue, String query) {
  final folded = foldVietnamese(query.trim());
  final words = folded.split(RegExp(r'\s+'));

  List<T> matches<T>(
    List<T> items,
    String Function(T) nameOf, [
    String Function(T)? artistOf,
  ]) {
    final first = <T>[];
    final others = <T>[];
    for (final item in items) {
      final name = foldVietnamese(nameOf(item));
      final text = artistOf == null
          ? name
          : '$name ${foldVietnamese(artistOf(item))}';
      if (!words.every(text.contains)) continue;
      (name.startsWith(folded) ? first : others).add(item);
    }
    return [...first, ...others];
  }

  return (
    artists: matches(catalogue.artists, (artist) => artist.name),
    categories: matches(catalogue.categories, (category) => category.name),
    albums: matches(
      catalogue.albums,
      (album) => album.name,
      (album) => album.artistName,
    ),
    songs: matches(
      catalogue.songs,
      (song) => song.name,
      (song) => song.artistName,
    ),
  );
}
