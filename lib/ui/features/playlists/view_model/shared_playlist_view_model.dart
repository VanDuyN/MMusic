import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/shared_playlist.dart';
import 'package:mmusic/data/repositories/sharing_repository.dart';

/// The playlist behind a shared link, by its code. Asked for each time it is
/// opened: its owner can change it or take it back.
final sharedPlaylistProvider = FutureProvider.autoDispose
    .family<SharedPlaylist, String>(
      (ref, code) => ref.watch(sharingRepositoryProvider).playlist(code),
    );
