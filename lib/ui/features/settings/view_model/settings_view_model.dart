import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/repositories/history_repository.dart';

final settingsViewModelProvider =
    NotifierProvider.autoDispose<SettingsViewModel, int>(SettingsViewModel.new);

/// The state is how many songs the listening history holds.
class SettingsViewModel extends Notifier<int> {
  @override
  int build() => ref.watch(historyRepositoryProvider).length;

  void clearHistory() => ref.read(historyRepositoryProvider.notifier).clear();
}
