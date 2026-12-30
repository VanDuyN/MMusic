import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/playlist.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/view_models/playlists_view_model.dart';
import 'package:mmusic/ui/core/view_models/session_view_model.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/name_dialog.dart';

/// Asks which playlist [song] goes to, and says when it is there. Leads to the
/// login screen when nobody is logged in.
Future<void> addToPlaylist(
  BuildContext context,
  WidgetRef ref,
  Song song,
) async {
  if (!ref.read(sessionViewModelProvider).isLoggedIn) {
    showNotice(context, context.l10n.playlistsNeedLogin);
    await context.push<void>(Routes.login);
    return;
  }
  final name = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.darkGray,
    builder: (_) =>
        FractionallySizedBox(heightFactor: 0.6, child: _PlaylistPicker(song)),
  );
  if (name != null && context.mounted) {
    showNotice(context, context.l10n.addedToPlaylist(name));
  }
}

/// Asks for a name and makes a playlist. Null when the user gave up.
Future<Playlist?> createPlaylist(BuildContext context, WidgetRef ref) async {
  Playlist? created;
  final playlists = ref.read(playlistsViewModelProvider.notifier);
  await showDialog<bool>(
    context: context,
    builder: (context) => PlaylistNameDialog(
      title: context.l10n.newPlaylist,
      onSave: (name) async => created = await playlists.create(name),
    ),
  );
  return created;
}

class PlaylistNameDialog extends StatelessWidget {
  const PlaylistNameDialog({
    super.key,
    required this.title,
    required this.onSave,
    this.initialName = '',
  });

  final String title;
  final String initialName;
  final Future<void> Function(String name) onSave;

  @override
  Widget build(BuildContext context) => NameDialog(
    title: title,
    label: context.l10n.playlistName,
    initialName: initialName,
    emptyMessage: context.l10n.playlistNameRequired,
    maxLength: 100,
    conflictMessage: context.l10n.tooManyPlaylists,
    onSave: onSave,
  );
}

/// Closes with the name of the playlist that has the song now.
class _PlaylistPicker extends ConsumerStatefulWidget {
  const _PlaylistPicker(this.song);

  final Song song;

  @override
  ConsumerState<_PlaylistPicker> createState() => _PlaylistPickerState();
}

class _PlaylistPickerState extends ConsumerState<_PlaylistPicker> {
  bool _isAdding = false;

  /// Notices would be hidden behind the sheet.
  String? _problem;

  Future<void> _add(Playlist playlist) async {
    if (_isAdding) return;
    setState(() {
      _isAdding = true;
      _problem = null;
    });
    try {
      await ref
          .read(playlistsViewModelProvider.notifier)
          .addSong(playlist, widget.song.id);
      if (mounted) Navigator.of(context).pop(playlist.name);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(
        () => _problem = error.kind == ApiErrorKind.conflict
            ? context.l10n.playlistFull
            : describeError(context, error),
      );
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  Future<void> _addToNew() async {
    final playlist = await createPlaylist(context, ref);
    if (playlist != null && mounted) await _add(playlist);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final problem = _problem;
    return Column(
      children: [
        ListTile(
          title: Text(
            l10n.addToPlaylist,
            style: const TextStyle(
              color: AppColors.text80,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (problem != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              problem,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ListTile(
          leading: const Icon(Icons.add, color: AppColors.accent),
          title: Text(
            l10n.newPlaylist,
            style: const TextStyle(color: AppColors.text),
          ),
          enabled: !_isAdding,
          onTap: _addToNew,
        ),
        Expanded(
          child: LoaderView(
            value: ref.watch(playlistsViewModelProvider),
            onRetry: () =>
                ref.read(playlistsViewModelProvider.notifier).reload().ignore(),
            emptyText: l10n.noPlaylists,
            builder: (context, playlists) => ListView.builder(
              itemCount: playlists.length,
              itemBuilder: (context, index) {
                final playlist = playlists[index];
                final hasSong = playlist.songIds.contains(widget.song.id);
                return ListTile(
                  leading: Icon(
                    hasSong ? Icons.check : Icons.queue_music,
                    color: AppColors.accent,
                  ),
                  title: Text(
                    playlist.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.text),
                  ),
                  subtitle: Text(
                    hasSong
                        ? l10n.alreadyInPlaylist
                        : l10n.songCount(playlist.songIds.length),
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  onTap: hasSong || _isAdding ? null : () => _add(playlist),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
