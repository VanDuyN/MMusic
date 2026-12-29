const _groups = {
  'a': 'àáảãạăằắẳẵặâầấẩẫậ',
  'e': 'èéẻẽẹêềếểễệ',
  'i': 'ìíỉĩị',
  'o': 'òóỏõọôồốổỗộơờớởỡợ',
  'u': 'ùúủũụưừứửữự',
  'y': 'ỳýỷỹỵ',
  'd': 'đ',
};

final _plain = {
  for (final MapEntry(key: plain, value: accented) in _groups.entries)
    for (final letter in accented.split('')) letter: plain,
};

// Some keyboards type the accents as separate characters.
final _combining = RegExp('[\u0300-\u036f]');

/// [text] in lower case without accents, so that "co chang" finds "Có Chàng".
String foldVietnamese(String text) => text
    .toLowerCase()
    .replaceAll(_combining, '')
    .split('')
    .map((letter) => _plain[letter] ?? letter)
    .join();
