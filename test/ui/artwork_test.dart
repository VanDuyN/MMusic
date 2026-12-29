import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';

import '../support/no_pictures.dart';

void main() {
  final logo = find.byWidgetPredicate(
    (widget) => widget is Image && widget.image is AssetImage,
  );
  late NoPictures server;

  setUp(() {
    server = NoPictures();
    CachedNetworkImageProvider.defaultCacheManager = server;
  });

  testWidgets('shows the logo when there is no picture', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Artwork('', width: 60)));
    expect(logo, findsOneWidget);
    expect(server.asked, isEmpty);
  });

  testWidgets('shows the logo when the picture cannot be loaded', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Artwork('images/gone.png', width: 60)),
    );
    await tester.pumpAndSettle();
    expect(server.asked.single, endsWith('/images/gone.png'));
    expect(logo, findsOneWidget);
  });

  testWidgets('decodes at the size on screen', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Artwork('images/a.png', width: 60)),
    );
    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.memCacheWidth, 60 * tester.view.devicePixelRatio);
  });
}
