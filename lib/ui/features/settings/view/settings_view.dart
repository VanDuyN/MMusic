import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';
import 'package:mmusic/ui/features/settings/view_model/settings_view_model.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyLength = ref.watch(settingsViewModelProvider);
    return PageScaffold(
      title: context.l10n.settings,
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.history, color: AppColors.primary),
            title: Text(context.l10n.clearHistory),
            subtitle: Text(
              context.l10n.historySubtitle(historyLength),
              style: const TextStyle(color: AppColors.text60),
            ),
            enabled: historyLength > 0,
            onTap: () => _confirmClear(context, ref),
          ),
          ListTile(
            leading: const Icon(
              Icons.description_outlined,
              color: AppColors.primary,
            ),
            title: Text(context.l10n.openSourceLicences),
            onTap: () =>
                showLicensePage(context: context, applicationName: 'Music MFA'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text(context.l10n.clearHistoryQuestion),
        content: Text(context.l10n.clearHistoryBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    ref.read(settingsViewModelProvider.notifier).clearHistory();
    showNotice(context, context.l10n.historyCleared);
  }
}
