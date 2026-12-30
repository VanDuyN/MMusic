import 'package:mmusic/data/models/song.dart';

/// Some of the songs that match a search.
typedef SongPage = ({
  List<Song> songs,

  /// Where the next page starts. Null after the last one.
  int? next,

  /// Whether they were found in the list on the device, because the server could
  /// not be reached.
  bool isSaved,
});
