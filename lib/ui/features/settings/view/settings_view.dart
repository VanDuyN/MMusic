import 'package:flutter/material.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';
import 'package:provider/provider.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryRepository>();
    return PageScaffold(
      title: 'Cài đặt',
      body: ListView(
        children: [
          ListTile(
            leading: Icon(Icons.history, color: TColor.primary),
            title: const Text('Xoá lịch sử nghe'),
            subtitle: Text(
              '${history.ids.length} bài hát, chỉ lưu trên máy này',
              style: TextStyle(color: TColor.primaryText60),
            ),
            enabled: history.ids.isNotEmpty,
            onTap: () => _confirmClear(context, history),
          ),
          ListTile(
            leading: Icon(Icons.description_outlined, color: TColor.primary),
            title: const Text('Giấy phép mã nguồn mở'),
            onTap: () =>
                showLicensePage(context: context, applicationName: 'Music MFA'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(
    BuildContext context,
    HistoryRepository history,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: TColor.bg,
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
    if (confirmed != true) return;
    history.clear();
    if (context.mounted) showNotice(context, 'Đã xoá lịch sử nghe');
  }
}
