import 'package:oktop_app/features/capture/domain/logic/capture_thresholds.dart';

/// The size to scale a [width] x [height] picture to so that its long side is at most
/// [CaptureThresholds.uploadLongSide], keeping the proportions. A smaller picture is left as it is.
({int width, int height}) uploadSize(int width, int height) {
  final long = width > height ? width : height;
  if (long <= CaptureThresholds.uploadLongSide) {
    return (width: width, height: height);
  }
  final scale = CaptureThresholds.uploadLongSide / long;
  return (width: (width * scale).round(), height: (height * scale).round());
}
