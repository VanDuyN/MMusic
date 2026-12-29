import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/features/player/view_model/sleep_timer_view_model.dart';

/// Opens the choice of when the music stops by itself.
class SleepTimerButton extends ConsumerWidget {
  const SleepTimerButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOn = ref.watch(sleepTimerViewModelProvider) != null;
    return IconButton(
      tooltip: context.l10n.sleepTimer,
      isSelected: isOn,
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppColors.darkGray,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => const _SleepTimerMenu(),
      ),
      icon: const Icon(Icons.bedtime_outlined),
      selectedIcon: const Icon(Icons.bedtime),
    );
  }
}

class _SleepTimerMenu extends ConsumerWidget {
  const _SleepTimerMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final endsAt = ref.watch(sleepTimerViewModelProvider);
    final timer = ref.read(sleepTimerViewModelProvider.notifier);
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                l10n.sleepTimer,
                style: const TextStyle(
                  color: AppColors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: endsAt == null
                  ? null
                  : Text(
                      l10n.musicStopsAt(
                        TimeOfDay.fromDateTime(endsAt).format(context),
                      ),
                      style: const TextStyle(color: AppColors.text60),
                    ),
            ),
            for (final delay in SleepTimerViewModel.choices)
              ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: Text(l10n.afterMinutes(delay.inMinutes)),
                onTap: () {
                  timer.start(delay);
                  Navigator.pop(context);
                },
              ),
            if (endsAt != null)
              ListTile(
                leading: const Icon(Icons.timer_off_outlined),
                title: Text(l10n.turnOffSleepTimer),
                onTap: () {
                  timer.cancel();
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}
