import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/audio/queue_shuffle_order.dart';

void main() {
  late QueueShuffleOrder order;

  setUp(() {
    order = QueueShuffleOrder()
      ..insert(0, 4)
      ..indices.setAll(0, [2, 0, 3, 1]);
  });

  test('adds after everything else', () {
    order.insert(4, 1);
    expect(order.indices, [2, 0, 3, 1, 4]);
  });

  test('adds before everything else', () {
    order
      ..insertAfter = QueueShuffleOrder.atStart
      ..insert(1, 1);
    expect(order.indices, [1, 3, 0, 4, 2]);
  });

  test('adds after the chosen song and renumbers the others', () {
    order
      ..insertAfter = 0
      ..insert(1, 1);
    expect(order.indices, [3, 0, 1, 4, 2]);
  });
}
