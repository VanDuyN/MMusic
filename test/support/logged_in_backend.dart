import 'fake_backend.dart';
import 'history_server.dart';
import 'sample_catalogue.dart';

/// The sample catalogue, and an account with a favourite and a playlist.
Map<String, Handler> loggedInHandlers() => {
  ...catalogueHandlers(),
  'getDataUser': (_) => json({
    'status': true,
    'data': {'email': 'a@b.c', 'name': 'Người Dùng'},
  }),
  'syncHistory': HistoryServer().call,
  'getSuggestedSongs': (_) => json({
    'status': true,
    'success': ['s3', 's2'],
  }),
  'getAllFavourite': (_) => json({
    'status': true,
    'success': ['s1'],
  }),
  'getAllPlaylist': (_) => json({
    'status': true,
    'success': [
      {
        '_id': 'p1',
        'name': 'Đi đường',
        'songs': ['s1', 's2'],
      },
    ],
  }),
};
