import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/features/player/view_model/queue_view_model.dart';

Future<void> showQueue(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: AppColors.darkGray,
  builder: (_) =>
      const FractionallySizedBox(heightFactor: 0.7, child: QueueSheet()),
);

/// The songs that will be played. While shuffling they keep their order: it is
/// the player's, not the user's.
class QueueSheet extends ConsumerWidget {
  const QueueSheet({super.key});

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
          child: Text(
            context.l10n.queue,
            style: const TextStyle(
              color: AppColors.text80,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? EmptyText(context.l10n.nothingPlaying)
              : ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  itemCount: entries.length,
                  onReorderItem: queue.move,
                  itemBuilder: (context, position) {
                    final entry = entries[position];
                    return _QueueRow(
                      // The same song can be in the queue twice.
                      key: ObjectKey(entry.song),
                      entry: entry,
                      dragPosition: isShuffled ? null : position,
                      onTap: () => queue.play(entry),
                      onRemove: () => queue.remove(entry),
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
    super.key,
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
