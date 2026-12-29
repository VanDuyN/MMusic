import 'package:flutter/material.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/features/player/widgets/playback_error_notice.dart';
import 'package:mmusic/ui/features/shell/view/splash_view.dart';
import 'package:provider/provider.dart';

class MMusicApp extends StatelessWidget {
  const MMusicApp({
    super.key,
    required this.auth,
    required this.catalog,
    required this.favourites,
    required this.history,
    required this.songHandler,
  });

  final AuthRepository auth;
  final CatalogRepository catalog;
  final FavouritesRepository favourites;
  final HistoryRepository history;
  final SongHandler songHandler;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: favourites),
        ChangeNotifierProvider.value(value: history),
        Provider.value(value: catalog),
        Provider.value(value: songHandler),
      ],
      child: MaterialApp(
        title: 'Music MFA',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'Roboto',
          scaffoldBackgroundColor: TColor.bg,
          textTheme: Theme.of(context).textTheme.apply(
            bodyColor: TColor.primaryText,
            displayColor: TColor.primaryText,
          ),
          colorScheme: ColorScheme.fromSeed(seedColor: TColor.primary),
          useMaterial3: false,
        ),
        builder: (_, child) => PlaybackErrorNotice(child: child!),
        home: const SplashView(),
      ),
    );
  }
}
