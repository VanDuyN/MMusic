import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/view_model/song_model.dart';

void main() {
  test('SongModel reads the field names the API actually sends', () {
    final song = SongModel.fromJson({
      '_id': '1',
      'name': 'Demo',
      'idAtrist': ['a1'],
      'idCastegory': ['c1'],
      'song': 'audio/demo.mp3',
      'image': 'images/demo.png',
      'lirics': 'la la',
    });

    expect(song.idArtist, ['a1']);
    expect(song.idCategory, ['c1']);
    expect(song.lyrics, 'la la');
  });
}
