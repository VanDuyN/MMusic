import 'package:flutter/material.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';

/// Nothing sends notifications yet, so this says that there are none.
class NotificationView extends StatelessWidget {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: context.l10n.notifications,
      body: EmptyText(context.l10n.noNotifications),
    );
  }
}
