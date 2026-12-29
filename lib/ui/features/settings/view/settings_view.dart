import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
      title: 'Cài đặt',
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.history, color: AppColors.primary),
            title: const Text('Xoá lịch sử nghe'),
            subtitle: Text(
              '$historyLength bài hát, chỉ lưu trên máy này',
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
            title: const Text('Giấy phép mã nguồn mở'),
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
        title: const Text('Xoá lịch sử nghe?'),
        content: const Text('Danh sách nghe gần đây sẽ trống.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Huỷ'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Xoá'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    ref.read(settingsViewModelProvider.notifier).clearHistory();
    showNotice(context, 'Đã xoá lịch sử nghe');
  }
}
