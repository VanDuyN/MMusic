import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:share_plus/share_plus.dart';

final _log = Logger('share');

final shareSheetProvider = Provider<ShareSheet>((ref) => const ShareSheet());

/// The system's list of apps to send something with.
class ShareSheet {
  const ShareSheet([this._open = _openSystemSheet]);

  final Future<void> Function(ShareParams params) _open;

  static Future<void> _openSystemSheet(ShareParams params) =>
      SharePlus.instance.share(params);

  /// False when there is no such list and [text] was copied instead. An iPad
  /// points the list at [origin].
  Future<bool> send(String text, {Rect? origin}) async {
    try {
      await _open(ShareParams(text: text, sharePositionOrigin: origin));
      return true;
    } catch (error, stack) {
      _log.warning('The share sheet did not open', error, stack);
      await Clipboard.setData(ClipboardData(text: text));
      return false;
    }
  }
}
