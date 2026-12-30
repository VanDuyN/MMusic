import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/view_models/session_view_model.dart';
import 'package:mmusic/ui/features/auth/view/change_password_view.dart';
import 'package:mmusic/ui/features/auth/view/delete_account_view.dart';
import 'package:mmusic/ui/features/auth/view/login_view.dart';
import 'package:mmusic/ui/features/auth/view/register_view.dart';
import 'package:mmusic/ui/features/notifications/view/notification_view.dart';
import 'package:mmusic/ui/features/player/view/player_view.dart';
import 'package:mmusic/ui/features/playlists/view/playlist_view.dart';
import 'package:mmusic/ui/features/playlists/view/playlists_view.dart';
import 'package:mmusic/ui/features/playlists/view/shared_playlist_view.dart';
import 'package:mmusic/ui/features/profile/view/profile_view.dart';
import 'package:mmusic/ui/features/settings/view/settings_view.dart';
import 'package:mmusic/ui/features/shell/view/main_tabs.dart';
import 'package:mmusic/ui/features/shell/view/splash_view.dart';
import 'package:mmusic/ui/features/songs/view/favourite_songs_view.dart';
import 'package:mmusic/ui/features/songs/view/song_list_view.dart';
import 'package:mmusic/ui/features/songs/view_model/song_list_view_model.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = createRouter(
    isLoggedIn: () => ref.read(sessionViewModelProvider).isLoggedIn,
  );
  ref.listen(sessionViewModelProvider.select((session) => session.isLoggedIn), (
    _,
    isLoggedIn,
  ) {
    if (!isLoggedIn) leavePrivateScreen(router);
  });
  ref.onDispose(router.dispose);
  return router;
});

/// Runs the redirect again when the session has ended.
///
/// Not a `refreshListenable`: that one also runs on every login, at the moment
/// the login screen closes itself, and would put the screen back.
void leavePrivateScreen(GoRouter router) {
  if (_isPrivate(router.state.matchedLocation)) router.refresh();
}

/// The routes that need a session. Without one they lead to the login screen,
/// which returns here afterwards.
const _private = [Routes.profile, Routes.favourites, Routes.playlists];

/// Also what is below them, such as one playlist.
bool _isPrivate(String location) =>
    _private.any((path) => location == path || location.startsWith('$path/'));

/// The route table. Tests replace [home] to start on a single screen.
GoRouter createRouter({
  required bool Function() isLoggedIn,
  String initialLocation = Routes.splash,
  Widget home = const MainTabs(),
}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: (_, state) => _isPrivate(state.matchedLocation) && !isLoggedIn()
        ? Routes.withReturn(Routes.login, state.matchedLocation)
        : null,
    // An address that does not exist, for instance from an old link.
    onException: (_, _, router) => router.go(Routes.home),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashView()),
      GoRoute(
        path: Routes.home,
        builder: (_, _) => home,
        routes: [
          GoRoute(path: 'player', builder: (_, _) => const PlayerView()),
          GoRoute(path: 'settings', builder: (_, _) => const SettingsView()),
          GoRoute(
            path: 'notifications',
            builder: (_, _) => const NotificationView(),
          ),
          GoRoute(
            path: 'profile',
            builder: (_, _) => const ProfileView(),
            routes: [
              GoRoute(
                path: 'password',
                builder: (_, _) => const ChangePasswordView(),
              ),
              GoRoute(
                path: 'delete',
                builder: (_, _) => const DeleteAccountView(),
              ),
            ],
          ),
          GoRoute(
            path: 'favourites',
            builder: (_, _) => const FavouriteSongsView(),
          ),
          GoRoute(
            path: 'playlists',
            builder: (_, _) => const PlaylistsView(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) =>
                    PlaylistView(id: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: 'shared/:code',
            builder: (_, state) =>
                SharedPlaylistView(code: state.pathParameters['code']!),
          ),
          _songList('songs', SongListKind.song),
          _songList('albums', SongListKind.album),
          _songList('artists', SongListKind.artist),
          _songList('categories', SongListKind.category),
          GoRoute(
            path: 'login',
            builder: (_, state) => LoginView(
              from: state.uri.queryParameters['from'],
              initialEmail: state.extra as String? ?? '',
            ),
          ),
          GoRoute(
            path: 'register',
            builder: (_, state) =>
                RegisterView(from: state.uri.queryParameters['from']),
          ),
        ],
      ),
    ],
  );
}

GoRoute _songList(String path, SongListKind kind) => GoRoute(
  path: '$path/:id',
  builder: (_, state) =>
      SongListView(listKey: (kind: kind, id: state.pathParameters['id']!)),
);
