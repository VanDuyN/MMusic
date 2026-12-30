import 'dart:ui' show Rect;

import 'package:mmusic/data/services/share_sheet.dart';

/// Keeps what would have been sent.
class FakeShareSheet implements ShareSheet {
  final sent = <String>[];

  /// Whether the system has a share sheet; without one the text is copied.
  bool works = true;

  @override
  Future<bool> send(String text, {Rect? origin}) async {
    sent.add(text);
    return works;
  }
}
