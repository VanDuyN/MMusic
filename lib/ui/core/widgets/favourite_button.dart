import 'package:flutter/material.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/features/auth/view/login_view.dart';
import 'package:provider/provider.dart';

/// Marks a song as favourite. Logged out, it leads to the login screen.
class FavouriteButton extends StatelessWidget {
  const FavouriteButton({super.key, required this.songId, this.size = 30});

  final String songId;
  final double size;

  Future<void> _toggle(BuildContext context) async {
    if (!context.read<AuthRepository>().isLoggedIn) {
      showNotice(context, 'Đăng nhập để lưu bài hát yêu thích.');
      await LoginView.open(context);
      return;
    }
    try {
      await context.read<FavouritesRepository>().toggle(songId);
    } on ApiException catch (error) {
      if (context.mounted) showNotice(context, describeError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFavourite = context.select<FavouritesRepository, bool>(
      (favourites) => favourites.contains(songId),
    );
    return IconButton(
      tooltip: isFavourite ? 'Bỏ yêu thích' : 'Yêu thích',
      onPressed: () => _toggle(context),
      icon: Icon(
        isFavourite ? Icons.favorite : Icons.favorite_outline,
        size: size,
        color: TColor.primaryBottomIcon,
      ),
    );
  }
}
