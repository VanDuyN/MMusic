import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/widgets/player_deck.dart';

/// A screen opened from one of the tabs: back button, title in the middle, and
/// the song that is playing at the bottom.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          tooltip: context.l10n.back,
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_sharp, weight: 28),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.text80,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: actions,
      ),
      body: body,
      bottomNavigationBar: const ColoredBox(
        color: AppColors.background,
        child: SafeArea(top: false, child: PlayerDeck(isShared: true)),
      ),
    );
  }
}
