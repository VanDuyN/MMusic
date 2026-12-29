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
