import 'dart:ui';

/// Every colour of the app. Numbers in a name are the opacity in percent.
abstract final class AppColors {
  static const background = Color(0xff000000);

  static const primary = Color(0xff06a0b5);
  static const primary30 = Color.fromRGBO(6, 160, 181, 0.3);
  static const accent = Color(0xff00c2cb);
  static const accentLight = Color(0xffa6f3ff);
  static const sectionTitle = Color(0xff39c0d4);

  static const text = Color(0xffffffff);
  static const text80 = Color.fromRGBO(255, 255, 255, 0.8);
  static const text60 = Color.fromRGBO(255, 255, 255, 0.6);
  static const text35 = Color.fromRGBO(255, 255, 255, 0.35);
  static const text28 = Color.fromRGBO(255, 255, 255, 0.28);
  static const textMuted = Color(0xffc1c0c0);
  static const error = Color(0xfff64040);

  static const unfocused = Color(0xff63666e);
  static const darkGray = Color(0xff383849);
  static const lightGray = Color(0xffd0d1d4);
  static const tile20 = Color.fromRGBO(67, 99, 105, 0.2);
}
