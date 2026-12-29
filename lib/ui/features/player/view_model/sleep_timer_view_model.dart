import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/audio/song_handler.dart';

/// Not disposed with the screen: it has to run after the player is closed.
final sleepTimerViewModelProvider =
    NotifierProvider<SleepTimerViewModel, DateTime?>(SleepTimerViewModel.new);

/// Pauses the music after a while. The state is when, null while it is off.
///
/// Lives as long as the app does. On Android the playing service keeps the
/// processor awake, so the timer also runs with the screen off.
class SleepTimerViewModel extends Notifier<DateTime?> {
  static const choices = [
    Duration(minutes: 15),
    Duration(minutes: 30),
    Duration(minutes: 45),
    Duration(hours: 1),
  ];

  Timer? _timer;

  @override
  DateTime? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  /// Replaces the time that was set before.
  void start(Duration delay) {
    _timer?.cancel();
    _timer = Timer(delay, () {
      state = null;
      unawaited(ref.read(songHandlerProvider).pause());
    });
    state = DateTime.now().add(delay);
  }

  void cancel() {
    _timer?.cancel();
    state = null;
  }
}
