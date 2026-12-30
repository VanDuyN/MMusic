// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork =>
      'Cannot reach the server. Please check your connection.';

  @override
  String get errorTimeout =>
      'The server took too long to answer. Please try again.';

  @override
  String get errorUnauthorized => 'Please log in again.';

  @override
  String get errorNotFound => 'This could not be found.';

  @override
  String get errorConflict => 'This already exists.';

  @override
  String get errorRateLimited =>
      'Too many attempts. Please try again in a few minutes.';

  @override
  String get errorRejected => 'Some of the details are not valid.';

  @override
  String get errorServer => 'The server has a problem. Please try again later.';

  @override
  String get startupMisconfigured => 'The app is not configured correctly';

  @override
  String get startupFailed => 'The app could not start';

  @override
  String get startupFailedHint => 'Close the app completely and open it again.';

  @override
  String get playbackFailed => 'This song cannot be played.';

  @override
  String get sessionExpired => 'Your session has expired.';

  @override
  String get retry => 'Try again';

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get loading => 'Loading';

  @override
  String get delete => 'Clear';

  @override
  String get noData => 'Nothing here yet';

  @override
  String get noAlbums => 'No albums yet';

  @override
  String get noCategories => 'No genres yet';

  @override
  String get noSongs => 'No songs yet';

  @override
  String get noArtists => 'No artists yet';

  @override
  String get songs => 'Songs';

  @override
  String get artists => 'Artists';

  @override
  String get categories => 'Genres';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get previousSong => 'Previous song';

  @override
  String get restartSong => 'Restart song';

  @override
  String get nextSong => 'Next song';

  @override
  String get shuffleOn => 'Shuffle: on';

  @override
  String get shuffleOff => 'Shuffle: off';

  @override
  String get repeatOff => 'Repeat: off';

  @override
  String get repeatOne => 'Repeat: one song';

  @override
  String get repeatAll => 'Repeat: all';

  @override
  String get lyrics => 'Lyrics';

  @override
  String get instrumental => 'No singing';

  @override
  String get noLyrics => 'This song has no lyrics yet';

  @override
  String get nothingPlaying => 'Nothing is playing';

  @override
  String get favourite => 'Add to favourites';

  @override
  String get unfavourite => 'Remove from favourites';

  @override
  String get favouriteNeedsLogin => 'Log in to save favourite songs.';

  @override
  String get favouriteSongs => 'Favourite songs';

  @override
  String get favouritesNeedLogin => 'Log in to see your favourite songs';

  @override
  String get noFavourites => 'No favourite songs yet';

  @override
  String get settings => 'Settings';

  @override
  String get clearHistory => 'Clear listening history';

  @override
  String get clearHistoryQuestion => 'Clear listening history?';

  @override
  String get clearHistoryBody => 'Your recently played list will be empty.';

  @override
  String get clearHistoryEverywhereBody =>
      'Your recently played list will be empty on every device with this account.';

  @override
  String get historyCleared => 'Listening history cleared';

  @override
  String get openSourceLicences => 'Open source licences';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get guestGreeting => 'What would you like to hear?';

  @override
  String get notifications => 'Notifications';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get openMenu => 'Open menu';

  @override
  String get topAlbums => 'Popular albums';

  @override
  String get suggestedCategories => 'Suggested genres';

  @override
  String get forYou => 'For you';

  @override
  String get profile => 'Profile';

  @override
  String get notLoggedIn => 'You are not logged in';

  @override
  String get logIn => 'Log in';

  @override
  String get logOut => 'Log out';

  @override
  String get logOutQuestion => 'Log out?';

  @override
  String get logOutBody =>
      'You will need to log in again to see your favourite songs and playlists.';

  @override
  String get register => 'Sign up';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full name';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get noAccountQuestion => 'Don\'t have an account?';

  @override
  String get registerNow => 'Sign up now';

  @override
  String get haveAccountQuestion => 'Already have an account?';

  @override
  String get logInNow => 'Log in now';

  @override
  String get wrongCredentials => 'Wrong email or password.';

  @override
  String get emailTaken => 'This email is already registered.';

  @override
  String get accountCreated => 'Account created. Please log in.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get nameRequired => 'Please enter your full name';

  @override
  String get emailRequired => 'Please enter your email';

  @override
  String get emailInvalid => 'This is not a valid email';

  @override
  String get passwordRequired => 'Please enter your password';

  @override
  String get confirmationRequired => 'Please confirm your password';

  @override
  String get confirmationMismatch => 'The passwords do not match';

  @override
  String get home => 'Home';

  @override
  String get search => 'Search';

  @override
  String get library => 'Library';

  @override
  String get yourLibrary => 'Your library';

  @override
  String get likedSongs => 'Songs you like';

  @override
  String get recentlyPlayed => 'Recently played';

  @override
  String get noHistory => 'Songs you play will show up here';

  @override
  String get clearSearch => 'Clear the search';

  @override
  String get searchHint => 'Song or artist name';

  @override
  String get noResults => 'No results';

  @override
  String showAll(int count) {
    return 'Show all ($count)';
  }

  @override
  String passwordTooShort(int count) {
    return 'The password needs at least $count characters';
  }

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String historySubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0, kept on this phone only';
  }

  @override
  String historySyncedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0, shared by your devices';
  }

  @override
  String get album => 'Album';

  @override
  String get albums => 'Albums';

  @override
  String get artist => 'Artist';

  @override
  String get category => 'Genre';

  @override
  String get save => 'Save';

  @override
  String get changeName => 'Change the name';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get wrongCurrentPassword => 'The current password is wrong.';

  @override
  String get passwordChanged =>
      'Password changed. Other devices have been logged out.';

  @override
  String get songMenu => 'Options';

  @override
  String get playNext => 'Play next';

  @override
  String get addToQueue => 'Add to queue';

  @override
  String get willPlayNext => 'This song will play next';

  @override
  String get addedToQueue => 'Added to the queue';

  @override
  String get queue => 'Queue';

  @override
  String get removeFromQueue => 'Remove from the queue';

  @override
  String get moveInQueue => 'Drag to reorder';

  @override
  String get playlists => 'Playlists';

  @override
  String get playlistsNeedLogin => 'Log in to use playlists';

  @override
  String get noPlaylists => 'You have no playlists yet';

  @override
  String get newPlaylist => 'New playlist';

  @override
  String get playlistName => 'Playlist name';

  @override
  String get playlistNameRequired => 'Please enter a playlist name';

  @override
  String get tooManyPlaylists => 'You have reached the limit of playlists.';

  @override
  String get playlistFull => 'This playlist is full.';

  @override
  String get addToPlaylist => 'Add to playlist';

  @override
  String addedToPlaylist(String name) {
    return 'Added to $name';
  }

  @override
  String get alreadyInPlaylist => 'Already in this playlist';

  @override
  String get emptyPlaylist => 'This playlist has no songs yet';

  @override
  String get playlistGone => 'This playlist no longer exists';

  @override
  String get removeFromPlaylist => 'Remove from the playlist';

  @override
  String get renamePlaylist => 'Rename playlist';

  @override
  String get deletePlaylist => 'Delete playlist';

  @override
  String get deletePlaylistQuestion => 'Delete this playlist?';

  @override
  String deletePlaylistBody(String name) {
    return '\"$name\" will be deleted. Its songs stay in the app.';
  }

  @override
  String get savedCatalogue =>
      'The server cannot be reached. Showing the saved catalogue.';

  @override
  String passwordTooLong(int count) {
    return 'The password can have at most $count characters';
  }

  @override
  String get playbackPosition => 'Playback position';

  @override
  String playbackTime(String position, String total) {
    return '$position of $total';
  }

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String afterMinutes(int minutes) {
    return 'After $minutes minutes';
  }

  @override
  String musicStopsAt(String time) {
    return 'Music stops at $time';
  }

  @override
  String get turnOffSleepTimer => 'Turn off the timer';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountWarning =>
      'Your account, favourites and playlists will be deleted for good. This cannot be undone.';

  @override
  String get accountDeleted => 'Your account was deleted.';

  @override
  String get wrongPassword => 'The password is wrong.';

  @override
  String get song => 'Song';

  @override
  String get shareSong => 'Share song';

  @override
  String get sharePlaylist => 'Share playlist';

  @override
  String get sharePlaylistHint =>
      'Anyone with the link can see the name and the songs of this playlist.';

  @override
  String get sendLink => 'Send link';

  @override
  String get stopSharing => 'Stop sharing';

  @override
  String get stopSharingHint => 'Links you have sent will no longer open.';

  @override
  String get sharingStopped => 'The playlist is no longer shared.';

  @override
  String get linkCopied => 'Link copied.';

  @override
  String get sharedPlaylist => 'Shared playlist';

  @override
  String get playlistNotShared => 'This playlist is no longer shared';

  @override
  String get nowPlaying => 'Now playing';

  @override
  String get playAll => 'Play all';

  @override
  String get undo => 'Undo';

  @override
  String songRemoved(String title) {
    return 'Removed “$title”';
  }

  @override
  String get deleteForGood => 'Delete';

  @override
  String get emptyPlaylistHint =>
      'Open a song’s menu and choose Add to playlist.';

  @override
  String get noPlaylistsHint => 'Tap + at the top to make your first one.';

  @override
  String get noFavouritesHint =>
      'Tap the heart while a song plays to keep it here.';
}
