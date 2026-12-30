import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/removable_list.dart';
import 'package:mmusic/ui/features/player/view_model/queue_view_model.dart';

Future<void> showQueue(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: AppColors.darkGray,
  builder: (_) =>
      const FractionallySizedBox(heightFactor: 0.7, child: QueueSheet()),
);

/// The songs that will be played. Has its own messenger: a notice on the screen
/// below would be hidden behind the sheet.
class QueueSheet extends StatelessWidget {
  const QueueSheet({super.key});

  @override
  Widget build(BuildContext context) => const ScaffoldMessenger(
    child: Scaffold(backgroundColor: Colors.transparent, body: _Queue()),
  );
}

/// The songs that will be played. While shuffling they keep their order: it is
/// the player's, not the user's.
class _Queue extends ConsumerWidget {
  const _Queue();

  Future<void> _remove(
    BuildContext context,
    QueueViewModel queue,
    QueueEntry entry,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.songRemoved(entry.song.title);
    final putBack = await queue.remove(entry);
    if (!messenger.mounted) return;
    if (putBack == null) return messenger.hideCurrentSnackBar();
    showNoticeOn(messenger, message, onUndo: () => putBack().ignore());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(queueViewModelProvider);
    final queue = ref.read(queueViewModelProvider.notifier);
    final isShuffled = ref.watch(
      playbackViewModelProvider.select((it) => it.isShuffled),
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(15),
          child: Semantics(
            header: true,
            child: Text(
              context.l10n.queue,
              style: const TextStyle(
                color: AppColors.text80,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? EmptyText(context.l10n.nothingPlaying)
              : RemovableList(
                  items: entries,
                  // The same song can be in the queue twice.
                  keyOf: (entry) => ObjectKey(entry.song),
                  hasDragHandles: false,
                  onReorder: (from, to) {
                    // The place to put a song back is only right as long as
                    // the others stay where they are.
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    queue.move(from, to).ignore();
                  },
                  itemBuilder: (context, position) {
                    final entry = entries[position];
                    return _QueueRow(
                      entry: entry,
                      dragPosition: isShuffled ? null : position,
                      onTap: () => queue.play(entry),
                      onRemove: () => _remove(context, queue, entry),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({
    required this.entry,
    required this.dragPosition,
    required this.onTap,
    required this.onRemove,
  });

  final QueueEntry entry;

  /// Null when the row cannot be moved.
  final int? dragPosition;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final artist = entry.song.artist;
    return ListTile(
      onTap: onTap,
      selected: entry.isCurrent,
      title: Text(
        entry.song.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: entry.isCurrent ? AppColors.accent : AppColors.text,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: artist == null
          ? null
          : Text(
              artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: context.l10n.removeFromQueue,
            onPressed: onRemove,
            icon: const Icon(Icons.close, color: AppColors.textSecondary),
          ),
          if (dragPosition case final position?)
            ReorderableDragStartListener(
              index: position,
              child: Tooltip(
                message: context.l10n.moveInQueue,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(
                    Icons.drag_handle,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
