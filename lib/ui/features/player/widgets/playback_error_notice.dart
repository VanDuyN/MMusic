import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';

/// Tells the user, on whichever screen they are, that a song cannot be played.
class PlaybackErrorNotice extends ConsumerWidget {
  const PlaybackErrorNotice({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(playbackErrorCountProvider, (_, count) {
      if (count.hasValue) showNotice(context, context.l10n.playbackFailed);
    });
    return child;
  }
}
