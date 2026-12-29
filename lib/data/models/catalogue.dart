import 'package:mmusic/data/models/album.dart';
import 'package:mmusic/data/models/artist.dart';
import 'package:mmusic/data/models/music_category.dart';
import 'package:mmusic/data/models/song.dart';

typedef Catalogue = ({
  List<Artist> artists,
  List<MusicCategory> categories,
  List<Album> albums,
  List<Song> songs,
});

extension MostPlayed on List<Album> {
  /// The most played first; albums played equally often keep their order.
  List<Album> get mostPlayedFirst {
    final byPlays = indexed.toList()
      ..sort((a, b) {
        final difference = b.$2.plays.compareTo(a.$2.plays);
        return difference != 0 ? difference : a.$1.compareTo(b.$1);
      });
    return [for (final (_, album) in byPlays) album];
  }
}
