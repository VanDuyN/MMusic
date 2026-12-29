import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:provider/provider.dart';

/// Tells the user, on whichever screen they are, that a song cannot be played.
class PlaybackErrorNotice extends StatefulWidget {
  const PlaybackErrorNotice({super.key, required this.child});

  final Widget child;

  @override
  State<PlaybackErrorNotice> createState() => _PlaybackErrorNoticeState();
}

class _PlaybackErrorNoticeState extends State<PlaybackErrorNotice> {
  late final StreamSubscription<void> _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = context.read<SongHandler>().errors.listen((_) {
      if (mounted) showNotice(context, 'Không phát được bài hát này.');
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
