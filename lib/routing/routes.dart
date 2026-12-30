/// Every address in the app. Screens use these; the table that says what is
/// shown at each one is in `app_router.dart`.
abstract final class Routes {
  static const splash = '/splash';
  static const home = '/';
  static const player = '/player';
  static const settings = '/settings';
  static const notifications = '/notifications';
  static const login = '/login';
  static const register = '/register';

  /// For a logged-in user. Open these with `go`: only then does the router
  /// lead away from them when the session ends.
  static const profile = '/profile';
  static const changePassword = '/profile/password';
  static const deleteAccount = '/profile/delete';
  static const favourites = '/favourites';
  static const playlists = '/playlists';
  static String playlist(String id) => '$playlists/${Uri.encodeComponent(id)}';

  static String album(String id) => '/albums/${Uri.encodeComponent(id)}';
  static String artist(String id) => '/artists/${Uri.encodeComponent(id)}';
  static String category(String id) => '/categories/${Uri.encodeComponent(id)}';

  /// What shared links open; their pages on the backend name these addresses.
  /// Both are for everybody.
  static String song(String id) => '/songs/${Uri.encodeComponent(id)}';
  static String sharedPlaylist(String code) =>
      '/shared/${Uri.encodeComponent(code)}';

  /// The same address, remembering where the user was going before being asked
  /// to log in.
  static String withReturn(String path, String? from) => from == null
      ? path
      : Uri(path: path, queryParameters: {'from': from}).toString();
}
