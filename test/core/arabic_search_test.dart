import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/utils/arabic_search.dart';

void main() {
  test('a search does not care how the Arabic letters were typed', () {
    bool found(String q) => matchesSearch(q,
        name: 'إبراهيم عبد الله أبو حمزة', phone: '+970599123456');
    for (final q in ['ابراهيم', 'حمزه', 'عبدالله', 'حمزه ابراهيم', '٠٥٩٩']) {
      expect(found(q), isTrue, reason: q);
    }
    expect(found('عمر'), isFalse);
    expect(found('0567'), isFalse);
  });
}
