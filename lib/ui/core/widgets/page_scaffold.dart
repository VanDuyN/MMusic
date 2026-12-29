import 'package:flutter/material.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/features/player/widgets/player_deck.dart';

void openPage(BuildContext context, Widget page) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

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
        backgroundColor: TColor.bg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          tooltip: 'Quay lại',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_sharp, weight: 28),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: TColor.primaryText80,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: actions,
      ),
      body: body,
      bottomNavigationBar: ColoredBox(
        color: TColor.bg,
        child: const SafeArea(top: false, child: PlayerDeck()),
      ),
    );
  }
}
