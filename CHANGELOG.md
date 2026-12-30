# Changelog

## Unreleased (December 2026)

A rebuild from the inside. The screens look the same.

### Added

- A backend of its own, [mmusic-backend](https://github.com/VanDuyN/mmusic-backend),
  and a configurable address for it.
- Playlists whose songs can be moved with a long press, a queue that can be
  reordered, "play next", "add to queue".
- A sleep timer in the player.
- "Most played albums" on the home screen really is that: songs listened to for
  30 seconds, or half their length, are counted by the backend.
- Browsing and searching the catalogue without a connection, from the copy
  saved by the last visit.
- "For you" shows songs by the artists and genres you listen to, once logged in.
- Lyrics follow the music when a song has the time of each line. Tap a line to
  play from there.
- Share a song or a playlist as a link. A shared playlist can be made private
  again, which closes the links.
- Songs are searched by the server, 30 at a time, with more loaded on scrolling.
  The phone searches its saved list when the server cannot be reached.
- The listening history follows the account to other devices. It is still kept on
  the phone, so it works without a connection or an account.
- The app continues with the last queue after a restart.
- Change name, change password, delete the account.
- People who open the app every few days stay logged in: it renews the
  login token at the start.
- English next to Vietnamese.
- Loading, empty and error states with a retry on every screen that loads data,
  and pull to refresh.
- Listening history and favourites from real data in the library, which showed
  made-up numbers before.
- Tests, and CI that runs them.

### Fixed

- The licence of the bundled Roboto font was missing; it is now in the repository
  and on the licence page of the app.
- The playback notification on Android has an icon of its own. The launcher icon
  shows as a plain white shape in the status bar.
- Artist names stayed away after a retry when only their request had failed.
- Pulling down on the favourites or a playlist brings in songs that are new on
  the server.
- A song chosen while another one was still loading was ignored.
- Next and previous restarted the same song while it was set to repeat.
- The iPhone app had Flutter's own icon, and both apps opened with a white flash
  before the black screen.
- The header of the drawer fits large text and wide screens.
- The sleep timer button shows when a timer is set.
- Disabled rows, some icons and the edges of dialogs were black on black.
- Crashes on a missing token and on missing values in the server's answers.
- Shuffle, repeat and the heart in the player, which did nothing.
- Search now ignores Vietnamese accents.
- The status bar comes back on iOS after the splash screen.
- The player shows how long a song is as soon as that is known.
- A repeated list goes on when its last song cannot be loaded.
- The home screen fits with the phone's text at double size, and screen readers
  get the playback position as a time and hear which song is the current one.
- A heart tapped while the favourites are still loading stays as tapped, and the
  favourites screen reports a failed load instead of showing a partial list.

### Security

- The login token moved from plain preferences to the Keychain and Keystore.
- Release builds refuse an address without `https`.

### Changed

- The sign-in is also prolonged when coming back to an app that stayed open, not
  only when it starts.
- Coming back to the app loads the catalogue again when the last try failed or
  is more than an hour old, and the favourites when they could not be loaded.
- The catalogue is downloaded only when it has changed since the last visit.
- Typing in the search and saving the catalogue no longer hold up the screen
  with thousands of songs, and a new song no longer sends the whole queue, lyrics
  included, to the system again.
- Flutter 3.47, current packages and Android build files.
- One architecture and one state-management library (Riverpod) instead of GetX,
  Provider and `setState` side by side.
