import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/capture/domain/logic/upload_size.dart';

void main() {
  test('the long side becomes 1600 and the proportions are kept (portrait)',
      () {
    final s = uploadSize(2122, 2939); // the first trial photo
    expect(s.height, 1600);
    expect(s.width, 1155);
  });

  test('landscape too', () {
    final s = uploadSize(3000, 2000);
    expect(s.width, 1600);
    expect(s.height, 1067);
  });

  test('a picture already small enough is left alone', () {
    expect(uploadSize(1000, 1500), (width: 1000, height: 1500));
    expect(uploadSize(1600, 900), (width: 1600, height: 900));
  });
}
