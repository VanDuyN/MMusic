import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/search/fold_vietnamese.dart';

void main() {
  test('removes every Vietnamese accent', () {
    expect(
      foldVietnamese('Đường Về Nhà Ấy Khuỷu Ngẫm'),
      'duong ve nha ay khuyu ngam',
    );
  });

  test('accents typed as separate characters', () {
    expect(foldVietnamese('e\u0302\u0301m'), 'em');
  });
}
