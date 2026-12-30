import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/theme/app_motion.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/view_models/favourite_view_model.dart';
import 'package:mmusic/ui/core/view_models/session_view_model.dart';

/// Marks a song as favourite. Logged out, it leads to the login screen.
class FavouriteButton extends ConsumerStatefulWidget {
  const FavouriteButton({
    super.key,
    required this.songId,
    this.size = 30,
    this.onRemoved,
  });

  final String songId;
  final double size;

  /// The song is no longer a favourite. By then this button may be gone, as in
  /// a list of favourites.
  final VoidCallback? onRemoved;

  @override
  ConsumerState<FavouriteButton> createState() => _FavouriteButtonState();
}

class _FavouriteButtonState extends ConsumerState<FavouriteButton>
    with SingleTickerProviderStateMixin {
  late final _pop = AnimationController(
    vsync: this,
    duration: AppMotion.pop,
    value: 1,
  );
  late final _scale = Tween<double>(
    begin: 0.95,
    end: 1,
  ).animate(CurvedAnimation(parent: _pop, curve: AppMotion.curve));

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (!ref.read(sessionViewModelProvider).isLoggedIn) {
      showNotice(context, context.l10n.favouriteNeedsLogin);
      await context.push<void>(Routes.login);
      return;
    }
    // In a list of favourites, the button goes with the song.
    final messenger = ScaffoldMessenger.of(context);
    final onRemoved = widget.onRemoved;
    final songId = widget.songId;
    final isRemoving = ref.read(favouriteViewModelProvider(songId));
    try {
      await ref.read(favouriteViewModelProvider(songId).notifier).toggle();
      if (isRemoving) onRemoved?.call();
      // Only now is it saved. Another song may be shown by then.
      if (!mounted || songId != widget.songId || AppMotion.isOff(context)) {
        return;
      }
      if (ref.read(favouriteViewModelProvider(songId))) {
        _pop.forward(from: 0).ignore();
      }
    } on ApiException catch (error) {
      if (messenger.mounted) {
        showNoticeOn(messenger, describeError(messenger.context, error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFavourite = ref.watch(favouriteViewModelProvider(widget.songId));
    return IconButton(
      tooltip: isFavourite ? context.l10n.unfavourite : context.l10n.favourite,
      onPressed: _toggle,
      icon: ScaleTransition(
        scale: _scale,
        child: Icon(
          isFavourite ? Icons.favorite : Icons.favorite_outline,
          size: widget.size,
          color: AppColors.accent,
        ),
      ),
    );
  }
}
