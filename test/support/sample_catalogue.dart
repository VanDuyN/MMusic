import 'fake_backend.dart';

Map<String, dynamic> _song(String id, String name, String artist) => {
  '_id': id,
  'name': name,
  'idAtrist': [artist],
  'idCastegory': ['c1'],
  'song': 'audio/$id.mp3',
  'image': '',
  'lirics': id == 's1' ? 'Lời của bài một' : '',
};

final _songs = [
  _song('s1', 'Có Chàng Trai', 'a1'),
  _song('s2', 'Đêm Trăng', 'a2'),
  _song('s3', 'Mưa Rào', 'a1'),
];

/// Two artists, one category, one album and three songs.
Map<String, Handler> catalogueHandlers() => {
  'getAllArist': (_) => json({
    'status': true,
    'success': [
      {'_id': 'a1', 'name': 'Hoàng Dũng', 'title': 'Ca sĩ', 'image': ''},
      {'_id': 'a2', 'name': 'Bích Phương', 'title': 'Ca sĩ', 'image': ''},
    ],
  }),
  'getAllCategory': (_) => json({
    'status': true,
    'success': [
      {'_id': 'c1', 'name': 'Nhạc Trẻ', 'title': 'Mới', 'image': ''},
    ],
  }),
  'getAllAlbum': (_) => json({
    'status': true,
    'success': [
      {
        '_id': 'b1',
        'name': 'Album Mùa Hè',
        'title': 'Tuyển tập',
        'image': '',
        'idAtrist': 'a1',
        'song': ['s1', 's3'],
      },
    ],
  }),
  'getAllSong': (_) => json({'status': true, 'success': _songs}),
  'getSongByIds': (request) {
    final ids = (bodyOf(request)['ids'] as List).cast<String>();
    return json({
      'status': true,
      'success': [
        for (final song in _songs)
          if (ids.contains(song['_id'])) song,
      ],
    });
  },
  'getSongByIdArtist': (request) => json({
    'status': true,
    'success': [
      for (final song in _songs)
        if ((song['idAtrist'] as List).contains(bodyOf(request)['id'])) song,
    ],
  }),
  'getSongByIdCategory': (_) => json({'status': true, 'success': _songs}),
};
