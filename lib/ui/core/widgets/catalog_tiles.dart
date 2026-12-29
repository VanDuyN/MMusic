import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mmusic/data/models/album.dart';
import 'package:mmusic/data/models/artist.dart';
import 'package:mmusic/data/models/music_category.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/theme/cover_color.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';
import 'package:mmusic/ui/features/songs/view/song_list_view.dart';
import 'package:mmusic/ui/features/songs/view_model/song_list_view_model.dart';

/// A round portrait next to the name. Opens the artist's songs.
class ArtistTile extends StatelessWidget {
  const ArtistTile(this.artist, {super.key});

  final Artist artist;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openPage(
        context,
        SongListView(listKey: (kind: SongListKind.artist, id: artist.id)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 5, bottom: 10),
        child: Row(
          children: [
            ClipOval(child: Artwork(artist.image, width: 86, height: 86)),
            const SizedBox(width: 20),
            Expanded(child: _Name(artist.name, weight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

/// A square cover next to the name and the number of songs.
class AlbumTile extends StatelessWidget {
  const AlbumTile(this.album, {super.key});

  final Album album;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openPage(
        context,
        SongListView(listKey: (kind: SongListKind.album, id: album.id)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 15),
        child: Row(
          children: [
            Artwork(album.image, width: 84, height: 84),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Name(album.name, weight: FontWeight.w700),
                  Text(
                    '${album.songIds.length} bài hát',
                    style: TextStyle(
                      color: TColor.primaryText60,
                      fontSize: 15,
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

class _Name extends StatelessWidget {
  const _Name(this.text, {required this.weight});

  final String text;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: TColor.primaryText,
        fontSize: 20,
        fontWeight: weight,
      ),
    );
  }
}

/// A coloured card with a tilted cover in its corner.
class CategoryCard extends StatelessWidget {
  const CategoryCard(this.category, {super.key});

  final MusicCategory category;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openPage(
        context,
        SongListView(listKey: (kind: SongListKind.category, id: category.id)),
      ),
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: coverColor(category.id),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -15,
              bottom: -20,
              child: Transform.rotate(
                angle: pi / 4.5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Artwork(category.image, width: 96, height: 96),
                ),
              ),
            ),
            Container(
              width: 100,
              padding: const EdgeInsets.only(top: 20, left: 20),
              child: Text(
                category.name,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: TColor.primaryText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
