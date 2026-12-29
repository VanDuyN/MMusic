import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/view_models/favourite_view_model.dart';
import 'package:mmusic/ui/core/view_models/session_view_model.dart';

/// Marks a song as favourite. Logged out, it leads to the login screen.
class FavouriteButton extends ConsumerWidget {
  const FavouriteButton({super.key, required this.songId, this.size = 30});

  final String songId;
  final double size;

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    if (!ref.read(sessionViewModelProvider).isLoggedIn) {
      showNotice(context, 'Đăng nhập để lưu bài hát yêu thích.');
      await context.push<void>(Routes.login);
      return;
    }
    try {
      await ref.read(favouriteViewModelProvider(songId).notifier).toggle();
    } on ApiException catch (error) {
      if (context.mounted) showNotice(context, describeError(error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavourite = ref.watch(favouriteViewModelProvider(songId));
    return IconButton(
      tooltip: isFavourite ? 'Bỏ yêu thích' : 'Yêu thích',
      onPressed: () => _toggle(context, ref),
      icon: Icon(
        isFavourite ? Icons.favorite : Icons.favorite_outline,
        size: size,
        color: TColor.primaryBottomIcon,
      ),
    );
  }
}
