import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';

final favouriteViewModelProvider = NotifierProvider.autoDispose
    .family<FavouriteViewModel, bool, String>(FavouriteViewModel.new);

/// Whether one song is marked as favourite.
class FavouriteViewModel extends Notifier<bool> {
  FavouriteViewModel(this._songId);

  final String _songId;

  @override
  bool build() => ref.watch(
    favouritesRepositoryProvider.select((it) => it.contains(_songId)),
  );

  /// Needs a logged-in user. Throws an `ApiException` when the server refuses,
  /// after taking the change back.
  Future<void> toggle() =>
      ref.read(favouritesRepositoryProvider.notifier).toggle(_songId);
}
