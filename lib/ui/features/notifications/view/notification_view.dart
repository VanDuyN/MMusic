import 'package:flutter/material.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';

/// Nothing sends notifications yet, so this says that there are none.
class NotificationView extends StatelessWidget {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageScaffold(
      title: 'Thông báo',
      body: EmptyText('Chưa có thông báo nào'),
    );
  }
}
