import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:mmusic/ui/core/messages.dart';
import 'package:provider/provider.dart';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:mmusic/common/color_extension.dart';
import 'package:mmusic/common_widget/songs_playlist_cell.dart';
import 'package:mmusic/components/player_deck.dart';
import 'package:mmusic/services/song_handler.dart';
import 'package:mmusic/view_model/home_view_model.dart';
import 'package:mmusic/view_model/song_model.dart';
import 'package:scroll_to_index/scroll_to_index.dart';
import 'package:get/get.dart';

class ListSongFavourite extends StatefulWidget {
  final SongHandler songHandler;
  const ListSongFavourite({super.key, required this.songHandler});

  @override
  State<ListSongFavourite> createState() => _ListSongFavouriteState();
}

class _ListSongFavouriteState extends State<ListSongFavourite> {
  late AutoScrollController _autoScrollController;
  List<String> _queuedIds = const [];

  @override
  void initState() {
    super.initState();
    _autoScrollController = AutoScrollController();
  }

  Future<void> _initSongsAndNavigate(List<String> listSong) async {
    try {
      final songs = await HomeViewModel().getSongByIds(listSong);
      await widget.songHandler.initListSongs(songs: songs);
    } on Exception catch (error) {
      _queuedIds = const [];
      debugPrint('Favourite songs not loaded: $error');
    }
  }

  Widget _checkUser() {
    final isLoggedIn = context.watch<AuthRepository>().isLoggedIn;
    final favourites = context.watch<FavouritesRepository>();
    if (!isLoggedIn) {
      return const Center(child: Text('Người dùng không đăng nhập'));
    }
    final ids = favourites.ids;
    if (ids.isEmpty) {
      if (favourites.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      final error = favourites.error;
      return Center(
        child: Text(
          error == null
              ? 'Không có bài hát yêu thích nào'
              : describeError(error),
        ),
      );
    }
    if (!listEquals(ids, _queuedIds)) {
      _queuedIds = ids;
      unawaited(_initSongsAndNavigate(ids));
    }
    return StreamBuilder<List<MediaItem>>(
      stream: _getQueueStream(),
      builder: (context, snapshot) {
        final mediaItems = snapshot.data ?? [];
        return ListView.builder(
          shrinkWrap: true,
          primary: false,
          itemCount: mediaItems.length,
          itemBuilder: (context, index) {
            return SongsPlaylistCell(
              mObj: mediaItems[index],
              songHandler: widget.songHandler,
              isArtist: false,
              songs: mediaItems,
              index: index,
            );
          },
        );
      },
    );
  }

  Widget _buildPlayerDeck() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        PlayerDeck(
          songHandler: widget.songHandler,
          isLast: false,
          onTap: _scrollTo,
        ),
        Container(
          color: TColor.bg,
          child: const SizedBox(height: 30, width: double.infinity),
        ),
      ],
    );
  }

  void _scrollTo(int index) {
    _autoScrollController.scrollToIndex(
      index,
      preferPosition: AutoScrollPosition.middle,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void dispose() {
    _autoScrollController.dispose();
    super.dispose();
  }

  Stream<List<MediaItem>> _getQueueStream() {
    return widget.songHandler.queue.stream;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: TColor.bg,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(Icons.arrow_back_sharp, size: 28),
        ),
        title: Center(
          child: Text(
            "Yêu thích",
            style: TextStyle(
              color: TColor.primaryText80,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 5),
            child: IconButton(
              onPressed: () {},
              icon: const Icon(Icons.more_vert, size: 24),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _autoScrollController,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _checkUser(),
                    const SizedBox(height: 30),
                    PlayerDeck(
                      songHandler: widget.songHandler,
                      isLast: true,
                      onTap: _scrollTo,
                    ),
                  ],
                ),
              ),
            ),
          ),
          _buildPlayerDeck(),
        ],
      ),
    );
  }
}
