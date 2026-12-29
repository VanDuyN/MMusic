import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/services/session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

const secure = FlutterSecureStorage();

class BrokenStorage extends Fake implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<String?>.error(PlatformException(code: 'broken'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(SecureSessionStore, SharedPreferences)> create({
    Map<String, Object> preferences = const {},
    Map<String, String> keychain = const {},
    FlutterSecureStorage storage = secure,
  }) async {
    SharedPreferences.setMockInitialValues(preferences);
    FlutterSecureStorage.setMockInitialValues({...keychain});
    final prefs = await SharedPreferences.getInstance();
    return (SecureSessionStore(prefs, storage), prefs);
  }

  test('writes, reads and clears, never touching the preferences', () async {
    final (store, prefs) = await create();
    expect(await store.readToken(), isNull);
    await store.writeToken('abc');
    expect(await store.readToken(), 'abc');
    expect(await secure.read(key: 'token'), 'abc');
    expect(prefs.getString('token'), isNull);
    await store.clear();
    expect(await store.readToken(), isNull);
    expect(await secure.read(key: 'token'), isNull);
  });

  test('moves a plain-text token of an older version', () async {
    final (store, prefs) = await create(preferences: {'token': 'old'});
    expect(await store.readToken(), 'old');
    expect(prefs.getString('token'), isNull);
    expect(await secure.read(key: 'token'), 'old');
    expect(await store.readToken(), 'old');
  });

  test('ignores a Keychain token left by a deleted installation', () async {
    final (store, _) = await create(keychain: {'token': 'stale'});
    expect(await store.readToken(), isNull);
    expect(await secure.read(key: 'token'), isNull);
  });

  test('broken secure storage: no crash and no plain-text copy', () async {
    final (store, prefs) = await create(
      preferences: {'token': 'old'},
      storage: BrokenStorage(),
    );
    expect(await store.readToken(), 'old');
    expect(prefs.getString('token'), isNull);
    await store.writeToken('new');
    expect(prefs.getString('token'), isNull);
    await store.clear();
    expect(await store.readToken(), isNull);
  });
}
