import 'package:freezed_annotation/freezed_annotation.dart';

part 'favourites.freezed.dart';

/// The songs marked by the logged-in user, as far as they are known.
@freezed
abstract class Favourites with _$Favourites {
  const factory Favourites({
    /// Song ids, newest first.
    @Default(<String>[]) List<String> ids,
    @Default(false) bool isLoading,

    /// Why the last load failed; null after a success.
    Object? error,
  }) = _Favourites;

  const Favourites._();

  bool contains(String songId) => ids.contains(songId);
}
