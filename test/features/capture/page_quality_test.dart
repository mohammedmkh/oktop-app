import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/capture/domain/entities/page_check.dart';
import 'package:oktop_app/features/capture/domain/logic/page_quality.dart';

GrayImage image(int w, int h, int Function(int x, int y) pixel) {
  final p = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      p[y * w + x] = pixel(x, y);
    }
  }
  return GrayImage(w, h, p);
}

/// Black and white stripes 2 pixels wide: crisp, like printed text.
GrayImage crisp() => image(120, 120, (x, y) => (x ~/ 2) % 2 == 0 ? 20 : 235);

/// A heavy blur leaves no edges: a gentle slope.
GrayImage blurred() => image(120, 120, (x, y) => 100 + (x * 0.8).round());

void main() {
  test('a crisp picture is sharp and a blurred one is not', () {
    final sharp = PageQuality.measure(crisp()).sharpness;
    final soft = PageQuality.measure(blurred()).sharpness;
    expect(sharp, greaterThan(1000));
    expect(soft, lessThan(40));
  });

  test('measures brightness', () {
    expect(PageQuality.measure(image(50, 50, (x, y) => 0)).brightness, 0);
    expect(PageQuality.measure(image(50, 50, (x, y) => 255)).brightness, 255);
    expect(PageQuality.measure(image(50, 50, (x, y) => 100)).brightness, 100);
  });

  test('a good photo has no doubts', () {
    final q = PageQuality.measure(crisp());
    expect(q.doubts(width: 2000, height: 3000), isEmpty);
  });

  test('flags a blurry photo', () {
    final q = PageQuality.measure(blurred());
    expect(q.doubts(width: 2000, height: 3000), contains(PageDoubt.blurry));
  });

  test('flags a dark photo', () {
    final q = PageQuality.measure(
        image(120, 120, (x, y) => (x ~/ 2) % 2 == 0 ? 5 : 40));
    expect(q.doubts(width: 2000, height: 3000), contains(PageDoubt.dark));
  });

  test('flags a picture with too few pixels, by its shorter side', () {
    final q = PageQuality.measure(crisp());
    expect(q.doubts(width: 700, height: 3000), contains(PageDoubt.tooSmall));
    expect(q.doubts(width: 3000, height: 700), contains(PageDoubt.tooSmall));
    expect(q.doubts(width: 800, height: 3000),
        isNot(contains(PageDoubt.tooSmall)));
  });

  test('a picture too small to measure does not crash', () {
    final q = PageQuality.measure(image(2, 2, (x, y) => 128));
    expect(q.sharpness, 0);
  });
}
