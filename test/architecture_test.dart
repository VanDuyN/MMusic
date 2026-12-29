import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The import rules of docs/ARCHITECTURE.md.
///
/// A file in `lib/` whose path matches the pattern may not import anything that
/// starts with one of the values. Our own files are named from `lib/`.
final rules = <(RegExp, List<String>)>[
  (
    RegExp('^data/models/'),
    ['data/repositories/', 'data/services/', 'audio/', 'ui/', 'routing/'],
  ),
  (
    RegExp('^data/services/'),
    ['data/repositories/', 'audio/', 'ui/', 'routing/'],
  ),
  (RegExp('^data/repositories/'), ['audio/', 'ui/', 'routing/']),
  (RegExp('^audio/'), ['data/services/', 'ui/', 'routing/']),
  (
    RegExp('/view_models?/'),
    [
      'data/services/',
      'routing/',
      'package:dio/',
      'package:flutter/material.dart',
      'package:flutter/widgets.dart',
    ],
  ),
  (
    RegExp('^ui/.*/(view|widgets)/'),
    [
      'data/services/',
      'data/repositories/',
      'audio/',
      'routing/app_router.dart',
      'package:dio/',
    ],
  ),
  (RegExp('^ui/core/'), ['ui/features/']),
];

/// Replaced on purpose; docs/ARCHITECTURE.md says by what.
const removedPackages = ['get', 'provider', 'http', 'scroll_to_index'];
const removedFolders = [
  'api',
  'common',
  'common_widget',
  'components',
  'services',
  'view',
  'view_model',
];

Iterable<String> importsOf(String source) => RegExp(
  r"^(?:import|export) '([^']+)'",
  multiLine: true,
).allMatches(source).map((m) => m[1]!.replaceFirst('package:mmusic/', ''));

void main() {
  final sources = {
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        file.path.substring('lib/'.length): file.readAsStringSync(),
  };

  List<String> breaches(bool Function(String file, String target) isBanned) => [
    for (final MapEntry(key: file, value: source) in sources.entries)
      for (final target in importsOf(source))
        if (isBanned(file, target)) '$file imports $target',
  ];

  test('reads the imports', () {
    expect(
      importsOf(sources['app.dart']!),
      containsAll(['package:flutter/material.dart', 'routing/app_router.dart']),
    );
  });

  test('every layer imports only what it may', () {
    expect(
      breaches(
        (file, target) => rules.any(
          (rule) => rule.$1.hasMatch(file) && rule.$2.any(target.startsWith),
        ),
      ),
      isEmpty,
    );
  });

  test('features do not know each other', () {
    final feature = RegExp(r'^ui/features/(\w+)/');
    expect(
      breaches((file, target) {
        final from = feature.firstMatch(file)?[1];
        final to = feature.firstMatch(target)?[1];
        return from != null && to != null && from != to && from != 'shell';
      }),
      isEmpty,
    );
  });

  test('view models do not import a view or widget', () {
    expect(
      breaches(
        (file, target) =>
            file.contains(RegExp('/view_models?/')) &&
            target.contains(RegExp('^ui/.*/(view|widgets)/')),
      ),
      isEmpty,
    );
  });

  test('texts for the user are in the ARB files', () {
    final vietnamese = RegExp("'[^'\n]*[ăâđêôơưàảãáạ-ỹ][^'\n]*'");
    expect([
      for (final MapEntry(key: file, value: source) in sources.entries)
        if (!file.contains('/l10n/') && !file.endsWith('fold_vietnamese.dart'))
          for (final text in vietnamese.allMatches(source)) '$file: ${text[0]}',
    ], isEmpty);
  });

  test('removed packages and folders stay away', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect([
      for (final name in removedPackages)
        if (RegExp('^  $name:', multiLine: true).hasMatch(pubspec)) name,
    ], isEmpty);
    expect([
      for (final name in removedFolders)
        if (Directory('lib/$name').existsSync()) name,
    ], isEmpty);
  });
}
