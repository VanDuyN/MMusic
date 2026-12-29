import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/services/session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

const secure = FlutterSecureStorage();

/// A Keychain whose operations can be made to fail.
class FlakyStorage extends Fake implements FlutterSecureStorage {
  FlakyStorage([this.token]);

  String? token;
  bool failsRead = false;
  bool failsWrite = false;
  bool failsDelete = false;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final (fails, action) = switch (invocation.memberName) {
      #read => (failsRead, () {}),
      #write => (
        failsWrite,
        () => token = invocation.namedArguments[#value] as String?,
      ),
      #delete => (failsDelete, () => token = null),
      _ => throw UnimplementedError('${invocation.memberName}'),
    };
    if (fails) return Future<String?>.error(PlatformException(code: 'broken'));
    action();
    return Future<String?>.value(token);
  }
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

  test('a logout during a write is not undone by it', () async {
    final (store, _) = await create();
    final write = store.writeToken('abc');
    final clear = store.clear();
    await Future.wait([write, clear]);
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

  group('when the secure storage fails', () {
    /// The store as the next app start creates it: only what was persisted
    /// is left.
    Future<SecureSessionStore> restart(FlakyStorage storage) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      return SecureSessionStore(prefs, storage);
    }

    test('a stale token is never returned and its purge is retried', () async {
      final keychain = FlakyStorage('stale')..failsDelete = true;
      final (store, _) = await create(storage: keychain);
      expect(await store.readToken(), isNull);
      expect(await (await restart(keychain)).readToken(), isNull);
      expect(keychain.token, 'stale');

      keychain.failsDelete = false;
      expect(await (await restart(keychain)).readToken(), isNull);
      expect(keychain.token, isNull);
    });

    test('a login survives a restart after a failed purge', () async {
      final keychain = FlakyStorage('stale')..failsDelete = true;
      final (store, _) = await create(storage: keychain);
      await store.readToken();
      await store.writeToken('new');
      expect(await (await restart(keychain)).readToken(), 'new');
    });

    test('a logout holds across restarts until the next login', () async {
      final keychain = FlakyStorage();
      final (store, _) = await create(storage: keychain);
      await store.writeToken('abc');
      keychain.failsDelete = true;
      await store.clear();
      expect(keychain.token, 'abc');
      expect(await store.readToken(), isNull);
      expect(await (await restart(keychain)).readToken(), isNull);

      keychain.failsDelete = false;
      expect(await (await restart(keychain)).readToken(), isNull);
      expect(keychain.token, isNull);

      await (await restart(keychain)).writeToken('next');
      expect(await (await restart(keychain)).readToken(), 'next');
    });

    test('a failed write does not bring back the previous token', () async {
      final keychain = FlakyStorage();
      final (store, prefs) = await create(storage: keychain);
      await store.writeToken('first user');
      keychain.failsWrite = true;
      await store.writeToken('second user');
      expect(prefs.getString('token'), isNull);
      expect(await (await restart(keychain)).readToken(), isNull);
    });

    test('a failed migration keeps no plain-text copy', () async {
      final keychain = FlakyStorage('stale')..failsWrite = true;
      final (store, prefs) = await create(
        preferences: {'token': 'old'},
        storage: keychain,
      );
      expect(await store.readToken(), 'old');
      expect(prefs.getString('token'), isNull);
      expect(await (await restart(keychain)).readToken(), isNull);
    });

    test('a failed read is a missing token, not a crash', () async {
      final keychain = FlakyStorage();
      final (store, _) = await create(storage: keychain);
      await store.writeToken('abc');
      keychain.failsRead = true;
      expect(await store.readToken(), isNull);
      keychain.failsRead = false;
      expect(await store.readToken(), 'abc');
    });
  });
}
