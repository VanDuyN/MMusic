import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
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
      bottomNavigationBar: Container(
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
              indicatorColor: Colors.transparent,
              indicatorWeight: 1,
              labelColor: AppColors.primary,
              labelStyle: const TextStyle(fontSize: 10),
              unselectedLabelColor: AppColors.text28,
              unselectedLabelStyle: const TextStyle(fontSize: 10),
              tabs: [
                _tab(0, context.l10n.home, 'home_tab'),
                _tab(1, context.l10n.search, 'search_tab'),
                _tab(2, context.l10n.library, 'folder_tab'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(int index, String label, String image) {
    // The coloured images are the ones with the suffix.
    final suffix = _controller.index == index ? '_un' : '';
    return Tab(
      text: label,
      icon: Image.asset('assets/img/$image$suffix.png', width: 20, height: 20),
    );
  }
}
