import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:mmusic/config/logging.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<String?> printed;

  setUp(() {
    printed = [];
    final print = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add(message);
    addTearDown(() {
      debugPrint = print;
      Logger.root
        ..clearListeners()
        ..level = Level.INFO;
    });
  });

  test('a release build only logs what nobody handled', () {
    configureLogging(isRelease: true);
    Logger('x')
      ..warning('handled')
      ..severe('not handled', 'cause');
    expect(printed, ['[SEVERE] x: not handled: cause']);
  });

  test('an uncaught error is logged with its stack', () {
    final previous = PlatformDispatcher.instance.onError;
    addTearDown(() => PlatformDispatcher.instance.onError = previous);
    configureLogging(isRelease: true);
    installErrorHandler();

    final handled = PlatformDispatcher.instance.onError!(
      StateError('boom'),
      StackTrace.fromString('the stack'),
    );
    expect(handled, isTrue);
    expect(printed, [
      '[SEVERE] app: Uncaught error: Bad state: boom',
      'the stack',
    ]);
  });
}
