import 'package:get/get.dart';
import 'package:mmusic/services/song_handler.dart';
import 'package:mmusic/view/main_tabview/main_tabview.dart';

class SplashViewModel extends GetxController {
  final SongHandler songHandler;

  SplashViewModel({required this.songHandler});
  void loadView() async {
    await Future.delayed(const Duration(seconds: 2));
    Get.off(() => MainTabview(songHandler: songHandler));
  }
}
