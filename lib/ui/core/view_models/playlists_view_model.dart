import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/playlist.dart';
import 'package:mmusic/data/repositories/playlists_repository.dart';

final playlistsViewModelProvider =
    NotifierProvider.autoDispose<
      PlaylistsViewModel,
      AsyncValue<List<Playlist>>
    >(PlaylistsViewModel.new);

/// The user's playlists and what can be done with them. Every change throws an
/// `ApiException` when the server refuses it.
class PlaylistsViewModel extends Notifier<AsyncValue<List<Playlist>>> {
  PlaylistsRepository get _playlists =>
      ref.read(playlistsRepositoryProvider.notifier);

  @override
  AsyncValue<List<Playlist>> build() => ref.watch(playlistsRepositoryProvider);

  Future<void> reload() => _playlists.reload();
  Future<Playlist> create(String name) => _playlists.create(name);
  Future<void> rename(Playlist playlist, String name) =>
      _playlists.rename(playlist.id, name);
  Future<void> delete(Playlist playlist) => _playlists.delete(playlist.id);
  Future<void> addSong(Playlist playlist, String songId) =>
      _playlists.addSong(playlist.id, songId);
  Future<void> removeSong(Playlist playlist, String songId) =>
      _playlists.removeSong(playlist.id, songId);
  Future<void> moveSong(Playlist playlist, String songId, {String? before}) =>
      _playlists.moveSong(playlist.id, songId, before: before);
}
