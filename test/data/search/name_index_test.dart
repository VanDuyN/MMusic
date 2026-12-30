import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/search/name_index.dart';

void main() {
  final names = NameIndex(const [
    'Mưa Rào Hoàng Dũng',
    'Đêm Trăng Bích Phương',
    'Rào Thưa Bích Phương',
  ], (name) => name);

  test('needs every word, in any order, without accents', () {
    expect(names.find('dung MUA'), ['Mưa Rào Hoàng Dũng']);
    expect(names.find('mua trang'), isEmpty);
  });

  test('puts names that start with the query first', () {
    expect(names.find(' rao '), ['Rào Thưa Bích Phương', 'Mưa Rào Hoàng Dũng']);
  });

  test('ignores words after the first eight different ones', () {
    const eight = 'm u a r o h n d';
    expect(names.find('$eight zzz'), names.find(eight));
    expect(names.find('mua mua mua mua mua mua mua mua zzz'), isEmpty);
  });
}
