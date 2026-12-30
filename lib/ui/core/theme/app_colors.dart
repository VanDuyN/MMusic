import 'dart:ui';

/// Every colour of the app. Numbers in a name are the opacity in percent.
///
/// Text needs 4.5 to 1 against what is behind it and an icon 3 to 1:
/// test/ui/accessibility_test.dart measures the text of every screen.
abstract final class AppColors {
  static const background = Color(0xff000000);

  /// Raised above [background]: the player deck and the cards.
  static const surface = Color(0xff10191e);

  /// Stands in for what is loading: visible on [background], still quiet.
  static const skeleton = Color(0xff2b343b);

  static const primary = Color(0xff06a0b5);

  /// The brand colour behind white text, which [primary] is too light for.
  static const primaryStrong = Color(0xff0a7486);
  static const primaryDeep = Color(0xff06535f);
  static const primary30 = Color.fromRGBO(6, 160, 181, 0.3);
  static const accent = Color(0xff00c2cb);
  static const accentLight = Color(0xffa6f3ff);

  /// Text and icons on [accent] and [accentLight].
  static const onAccent = Color(0xff071a1d);
  static const sectionTitle = Color(0xff39c0d4);

  static const text = Color(0xffffffff);
  static const text80 = Color.fromRGBO(255, 255, 255, 0.8);
  static const textSecondary = Color(0xffb8c6ca);

  /// Only for the lines of the lyrics that are not being sung.
  static const text50 = Color.fromRGBO(255, 255, 255, 0.5);
  static const disabled = Color.fromRGBO(255, 255, 255, 0.38);
  static const error = Color(0xffffb4ab);

  /// What is left of a progress bar.
  static const track = Color.fromRGBO(255, 255, 255, 0.28);

  /// Hints and icons on the white search field.
  static const onLight = Color(0xff414b52);
  static const darkGray = Color(0xff383849);
  static const lightGray = Color(0xffd0d1d4);
}
