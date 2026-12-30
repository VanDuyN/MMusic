# Architecture

MMusic uses MVVM on top of repositories and services, as in Flutter's
[architecture guide](https://docs.flutter.dev/app-architecture/guide), with
Riverpod holding the state and wiring the parts together. State flows up, user
actions flow down.

What the app does not do yet is in [ROADMAP.md](ROADMAP.md).

```text
View ──actions──▶ ViewModel ──calls──▶ Repository ──▶ Service ──▶ HTTP, disk
     ◀──state────  (Notifier) ◀─models──            ◀── JSON ──
                       └─────▶ audio/ (queue, playback) ──▶ just_audio
```

## Các kiến trúc đã xét (what was considered)

Overall structure:

| Candidate | What it is | Strength here | Cost here | Decision |
|---|---|---|---|---|
| [MVVM with repositories and services](https://docs.flutter.dev/app-architecture/guide) | A view model per screen; repositories own the data, services wrap one source each | What the Flutter team strongly recommends; two layers are enough for screens that load and show lists | A view model file even for small screens | **Chosen** |
| [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html) with a domain layer | Entities and use cases in the middle, all dependencies pointing inwards | Rules survive a change of framework or database | Most use cases would only forward a call. Flutter's own [recommendations](https://docs.flutter.dev/app-architecture/recommendations) call the domain layer conditional, and overhead in most apps | Not chosen; the inward dependency rule is kept. **There is no domain layer** |
| Layer-first folders | `views/`, `view_models/`, `repositories/` at the top | Simple to start with | One feature is spread over the tree. The app had this, and it drifted | Not chosen |
| Feature-first folders throughout | Each feature owns its UI and its data | Features can be deleted whole | Songs, artists and albums are used by nearly every feature, so the data would be shared anyway | Not chosen |
| UI by feature, data by type | The layout of the [Compass case study](https://docs.flutter.dev/app-architecture/case-study) | Fits data that several screens share | Two rules to remember instead of one | **Chosen** |

State management:

| Candidate | Strength here | Cost here | Decision |
|---|---|---|---|
| [Riverpod](https://riverpod.dev/docs/whats_new) | `AsyncValue` is exactly the loading, data and error states every list needs; also does dependency injection; providers with arguments suit "songs of album X"; providers can be overridden in tests | Global provider declarations have to be learnt | **Chosen** |
| [flutter_bloc](https://bloclibrary.dev/architecture/) | Strict, well known, every change is traceable | An event or state class for each fetch, and a second library (`get_it`) for dependencies. Little of the state here is a machine with many transitions | Not chosen |
| `ChangeNotifier` + `provider` | In Flutter's guide, no new concept | Loading, error and disposal are written by hand for each screen | Replaced |
| GetX | Short | Hides dependencies in global lookups, mixes state with navigation | Removed |

## Stack

| Concern | Choice | Why |
|---|---|---|
| State and dependency injection | `flutter_riverpod` | above |
| Navigation | `go_router` | routes declared in one place, and one redirect decides who must sign in |
| HTTP | `dio` | interceptors: token, 401, retry of reads, debug log |
| Models | `freezed`, `json_serializable` | immutability, equality and JSON without handwritten code |
| Token | `flutter_secure_storage` | Keychain and Keystore instead of plain preferences |
| Small local data | `shared_preferences` | a list of ids and one cached JSON document do not need a database |
| Saved answers | JSON files, `path_provider` | the four catalogue lists are read whole; there is nothing to query. Kept with their `ETag`, so unchanged lists are not sent again |
| Images | `cached_network_image` | covers survive restarts and scroll smoothly |
| Text | `flutter_localizations`, ARB files | Vietnamese and English |
| Logs | `logging` | levels; a release build keeps only unhandled failures |
| Tests | `flutter_test` with hand-written fakes, `ProviderContainer.test` | |

Riverpod's code generator is not used: the providers are short, and generated
providers would add a step without removing much code.

## Folders

```text
lib/
  main.dart         composition root: real services, error handlers, runApp
  app.dart          MaterialApp.router: theme, languages, router
  config/           settings given at build time
  routing/          the route table and the sign-in redirect
  audio/            the queue and playback
  data/
    models/         immutable classes with fromJson
    search/         matching names without accents
    services/       HTTP client, token storage
    repositories/   the source of truth for one kind of data
  ui/
    core/           shared: l10n/ (ARB files) theme/ widgets/ view_models/ utils/
    features/<feature>/
      view/         whole screens
      view_model/   their state and actions
      widgets/      parts only this feature uses
```

`test/` mirrors `lib/`. Fakes are in `test/support/`. `test_server/` runs the
data layer against a real backend on this computer; it creates an account there
and refuses any other host. The command is in the README.

## Who may import what

| Code in | must not import |
|---|---|
| `data/models` | anything of ours except other models |
| `data/services` | repositories, `audio`, `ui`, `routing` |
| `data/repositories` | `audio`, `ui`, `routing` |
| `audio` | services, `ui`, `routing` |
| `view_model` | services, `material.dart` or `widgets.dart`, views, `routing` |
| `view`, `widgets` | services, repositories, `audio`, `dio` |
| `ui/core` | any feature |
| `ui/features/x` | feature `y`, except `shell`, which puts features together |

`test/architecture_test.dart` fails when one of these is broken, when
a removed package comes back, or when an old folder reappears.

## State

- A view model is a `Notifier` or `AsyncNotifier` named `<Screen>ViewModel`,
  with its provider in the same file. Its state is immutable.
- A view calls `ref.watch(provider)` for state and
  `ref.read(provider.notifier).action()` for actions. It holds no logic.
- Everything fetched is an `AsyncValue`, drawn by one widget (`LoaderView`), so
  a screen cannot forget its loading, empty or error state.
- After an `await`, a view model checks `ref.mounted` before it writes state.
- `setState` and controllers are only for what a single widget cares about,
  such as whether a password is visible.
- State that several screens share lives once, in the repository that owns it:
  the session in `AuthRepository`, favourites in `FavouritesRepository`,
  playlists in `PlaylistsRepository`, the listening history in
  `HistoryRepository`. These are notifiers themselves; `CatalogRepository` keeps
  a cache and has no state to watch.
- The player's own streams are the truth about playback, because it is also
  controlled from the notification. `PlaybackViewModel` only mirrors them, and
  `PlaybackMemory` writes down the history and the queue to continue with.

## Listening history

`HistoryRepository` keeps the last 50 songs on the device: one list for each
account and one for when nobody is logged in, which goes to the account at the
next login. Every entry has the time of its last play, and the list has the time
it was last cleared. With those, `ListeningHistory` can put the lists of two
devices together in any order and get the same result.

A sync sends the whole list and takes the answer of `POST /syncHistory`, plus
whatever was played meanwhile. It happens at login, after a new song, after
clearing and when the user comes back to the app. A failed one needs no repair,
because the next sends everything again.

## Sharing

A link is a page of the backend, `<API_BASE_URL>s/songs/<id>` or
`s/playlists/<code>`, because chat apps only make web addresses clickable. The page
has a button to `mmusic://open/songs/<id>` or `mmusic://open/shared/<code>`, which
go_router shows like any address of the app. Neither needs an account, and nothing
plays before a tap.

A playlist is private until its owner sends a link; the menu says what that gives
away and can close the links again. When the system has no share sheet, the link is
copied and a notice says so. `share_plus` opens the share sheet, which Flutter
cannot do itself.

Limits: the link holds the address this build talks to, so the receiver must be able
to reach it: `10.0.2.2` or an address on a home network is of no use to others.
Opening the app without the button needs App Links and Universal Links, and those a
domain with https. Any app can claim the `mmusic` scheme.

## Lyrics

A song has plain lyrics (`lirics` in the API) and may have the same words as an
LRC text, with the time of each line (`syncedLyrics`). `parseSyncedLyrics` turns
that into lines; a line without a time is left out, and a text without any gives
no lines, so the player falls back to the plain words. `currentLyricLineProvider`
turns the position, which changes several times a second, into the index of a
line, so the list is built again only with the next one.

The list scrolls to the line being sung, except for four seconds after the user
scrolled it. Only the current media item carries lyrics: for a whole queue they
would add up to megabytes.

## Suggestions

"For you" on the home screen comes from `POST /getSuggestedSongs`; the backend
explains the rule in its own ARCHITECTURE.md. `forYouProvider` syncs the history
first, so that the server knows what was just played. It asks again when the
catalogue is loaded again or the history is cleared, not after each song: the row
must not change under a finger. Guests, a phone without a connection and an older
backend get the first songs of the catalogue instead.

## Search

Artists, albums and genres are few and already in memory, so they match while
you type. Songs are asked from the backend once the typing rests for 300 ms, a
page of 30 at a time; the end of the list loads the next page when it is built.
`SearchViewModel` drops answers to earlier searches. `NameIndex` follows the
rule of the backend: every word, accents ignored, names that start with the
text first.

## Dependencies

Each repository and service has a provider next to its class. `main.dart`
overrides the few that need asynchronous set-up (preferences, the audio
handler). Tests override the HTTP adapter and the audio player, and run the
rest for real.

## Errors

Typed exceptions, one way:

1. A service throws `ApiException` with a `kind` (network, timeout,
   unauthorised…). Nothing else leaves the HTTP client.
2. A repository lets it through. It never turns a failure into an empty list.
   `CatalogRepository` falls back to the lists saved on the device when the
   server cannot be reached, and says so in `usesSavedCopy`; asking again by
   hand always reports the failure. A song search falls back to the same list
   and says so in its page (`isSaved`); a later page of it fails instead.
3. The view model's `AsyncValue` carries it.
4. The view shows `describeError(error)`, the one place that maps a kind to
   text. Text from the server is not shown.

Riverpod's automatic retry is switched off, because the HTTP client already
retries reads. Playback errors belong to no screen: one widget above the router
listens for them. Anything uncaught reaches the global handler and is logged.

## Models and JSON

After changing a model run `dart run build_runner build`. The generated
`*.freezed.dart` and `*.g.dart` files are committed, so a fresh clone builds
without that step.

Models are `freezed` classes. A missing or odd field gets a default; a missing
id throws, and the repository skips that item. The API's misspelt names
(`idAtrist`, `lirics`) appear only in `@JsonKey`. Nothing outside `data/` sees
JSON.

## Names

| What | File | Class |
|---|---|---|
| Screen | `view/search_view.dart` | `SearchView` |
| View model | `view_model/search_view_model.dart` | `SearchViewModel`, `searchViewModelProvider` |
| Repository | `catalog_repository.dart` | `CatalogRepository`, `catalogRepositoryProvider` |

Imports are always `package:mmusic/...`.

## Adding a feature

For example, comments on a song:

1. Model in `data/models/comment.dart`; run `dart run build_runner build`.
2. `CommentsRepository` and its provider, with a test.
3. `ui/features/comments/view_model/comments_view_model.dart`, with a test of
   loading, failure and each action.
4. `ui/features/comments/view/comments_view.dart`; texts go in
   `ui/core/l10n/*.arb`, read with `context.l10n`.
5. An address in `routing/routes.dart` and its screen in `routing/app_router.dart`.
   Screens navigate with `context.push(Routes.x)`. A screen that needs a session
   goes into `_private` there and is opened with `context.go`, so that the router
   can lead to the login screen and back.
6. `flutter analyze && flutter test`.
