import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/song_menu.dart';

/// One row of a song list. The song that is playing has a coloured name.
class SongTile extends ConsumerWidget {
  const SongTile({
    super.key,
    required this.song,
    required this.onTap,
    this.showArtist = true,
  });

  final Song song;
  final VoidCallback onTap;
  final bool showArtist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCurrent = ref.watch(
      playbackViewModelProvider.select((it) => it.song?.id == song.id),
    );
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(1),
        // As much below as above: buttons beside the row are centred on it.
        margin: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Artwork(song.image, width: 60, height: 60),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    // The colour says nothing to a screen reader.
                    selected: isCurrent,
                    child: Text(
                      song.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isCurrent ? AppColors.primary : AppColors.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (showArtist && song.artistName.isNotEmpty)
                    Text(
                      song.artistName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
            SongMenuButton(song: song),
          ],
        ),
      ),
    );
  }
}
