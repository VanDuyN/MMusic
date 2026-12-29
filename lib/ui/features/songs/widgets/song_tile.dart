import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:provider/provider.dart';

/// One row of a song list. The song that is playing has a coloured name.
class SongTile extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final handler = context.read<SongHandler>();
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(1),
        margin: const EdgeInsets.only(top: 10),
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
                  StreamBuilder<MediaItem?>(
                    initialData: handler.mediaItem.value,
                    stream: handler.mediaItem,
                    builder: (context, snapshot) => Text(
                      song.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: snapshot.data?.id == song.id
                            ? TColor.primary
                            : TColor.primaryText,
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
                      style: TextStyle(
                        color: TColor.primaryText60,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
