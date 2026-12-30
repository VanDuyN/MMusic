import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/core/widgets/player_deck.dart';
import 'package:mmusic/ui/features/home/view/home_view.dart';
import 'package:mmusic/ui/features/library/view/library_view.dart';
import 'package:mmusic/ui/features/search/view/search_view.dart';
import 'package:mmusic/ui/features/shell/widgets/session_notice.dart';

/// Home, search and library with the bar that switches between them.
class MainTabs extends ConsumerStatefulWidget {
  const MainTabs({super.key});

  @override
  ConsumerState<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends ConsumerState<MainTabs>
    with SingleTickerProviderStateMixin {
  late final _controller = TabController(length: 3, vsync: this);

  @override
  void initState() {
    super.initState();
    _controller.addListener(_closeKeyboard);
  }

  /// The search tab is kept alive, and its field would keep the focus with it.
  void _closeKeyboard() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus?.context?.findAncestorWidgetOfExactType<EditableText>() != null) {
      focus!.unfocus();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(catalogueIsSavedProvider, (_, isSaved) {
      if (isSaved) showNotice(context, context.l10n.savedCatalogue);
    });
    return Scaffold(
      body: SessionNotice(
        child: TabBarView(
          controller: _controller,
          children: const [HomeView(), SearchView(), LibraryView()],
        ),
      ),
      // The deck is part of the bar, so that notices appear above it.
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PlayerDeck(isShared: true),
          Container(
            decoration: const BoxDecoration(
              color: AppColors.background,
              boxShadow: [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 5,
                  offset: Offset(0, -3),
                ),
              ],
            ),
            child: BottomAppBar(
              color: Colors.transparent,
              elevation: 0,
              child: ListenableBuilder(
                listenable: _controller,
                builder: (_, _) => TabBar(
                  controller: _controller,
                  indicator: const _TabMark(),
                  labelColor: AppColors.accent,
                  labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  unselectedLabelColor: AppColors.textSecondary,
                  unselectedLabelStyle: const TextStyle(fontSize: 12),
                  tabs: [
                    _tab(0, context.l10n.home, 'home_tab'),
                    _tab(1, context.l10n.search, 'search_tab'),
                    _tab(2, context.l10n.library, 'folder_tab'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tab(int index, String label, String image) {
    return Tab(
      text: label,
      icon: Image.asset(
        'assets/img/$image.png',
        width: 20,
        height: 20,
        color: _controller.index == index
            ? AppColors.accent
            : AppColors.textSecondary,
      ),
    );
  }
}

/// A short line under the open tab, so that it is not told by colour alone.
class _TabMark extends Decoration {
  const _TabMark();

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _TabMarkPainter();
}

class _TabMarkPainter extends BoxPainter {
  static const _size = Size(20, 3);

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final tab = offset & (configuration.size ?? Size.zero);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          tab.center.dx - _size.width / 2,
          tab.bottom - _size.height,
          _size.width,
          _size.height,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = AppColors.accent,
    );
  }
}
