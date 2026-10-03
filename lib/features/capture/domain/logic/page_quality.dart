import 'dart:typed_data';

import 'package:oktop_app/features/capture/domain/entities/page_check.dart';
import 'package:oktop_app/features/capture/domain/logic/capture_thresholds.dart';

/// A grayscale picture: one byte per pixel (0 black, 255 white), row after row.
class GrayImage {
  GrayImage(this.width, this.height, this.pixels)
      : assert(pixels.length == width * height);

  final int width;
  final int height;
  final Uint8List pixels;
}

/// How sharp and how bright a picture is. Pure: it works on [GrayImage], so it is tested without a camera.
class PageQuality {
  const PageQuality({required this.sharpness, required this.brightness});

  /// Variance of the Laplacian: high for crisp edges and text, low for a blurred or flat picture.
  final double sharpness;

  /// Mean gray level, 0 to 255.
  final double brightness;

  factory PageQuality.measure(GrayImage g) {
    final w = g.width;
    final h = g.height;
    final p = g.pixels;
    var brightnessSum = 0;
    for (final v in p) {
      brightnessSum += v;
    }
    var n = 0;
    double sum = 0;
    double sumSq = 0;
    for (var y = 1; y < h - 1; y++) {
      for (var x = 1; x < w - 1; x++) {
        final i = y * w + x;
        final lap = p[i - w] + p[i + w] + p[i - 1] + p[i + 1] - 4 * p[i];
        sum += lap;
        sumSq += lap * lap;
        n++;
      }
    }
    final mean = n == 0 ? 0 : sum / n;
    final variance = n == 0 ? 0.0 : sumSq / n - mean * mean;
    return PageQuality(
      sharpness: variance,
      brightness: p.isEmpty ? 0 : brightnessSum / p.length,
    );
  }

  /// The photo problems this quality shows, for a picture of [width] x [height] pixels.
  List<PageDoubt> doubts({required int width, required int height}) => [
        if (sharpness < CaptureThresholds.blurVariance) PageDoubt.blurry,
        if (brightness < CaptureThresholds.darkBrightness) PageDoubt.dark,
        if ((width < height ? width : height) < CaptureThresholds.minShortSide)
          PageDoubt.tooSmall,
      ];
}
