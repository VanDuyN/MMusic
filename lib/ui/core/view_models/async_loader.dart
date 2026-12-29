import 'package:flutter/foundation.dart';

/// Loads something for a screen and remembers how that went.
class AsyncLoader<T extends Object> extends ChangeNotifier {
  AsyncLoader(this._fetch) {
    load();
  }

  final Future<T> Function() _fetch;

  /// The last value that arrived. Kept while reloading and when that fails.
  T? get data => _data;
  T? _data;

  /// Why the last load failed, or null.
  Object? get error => _error;
  Object? _error;

  bool get isLoading => _isLoading;
  bool _isLoading = false;

  int _latest = 0;
  bool _disposed = false;

  /// Loads again. Only the answer to the most recent call counts.
  Future<void> load() async {
    final call = ++_latest;
    _isLoading = true;
    notifyListeners();

    T? data;
    Object? error;
    try {
      data = await _fetch();
    } catch (e) {
      error = e;
    }
    if (_disposed || call != _latest) return;
    _data = data ?? _data;
    _error = error;
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
