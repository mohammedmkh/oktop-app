import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:oktop_app/features/capture/domain/logic/capture_thresholds.dart';
import 'package:oktop_app/features/capture/domain/logic/page_quality.dart';

/// A picture read from a file: its real size, and a small grayscale copy to measure sharpness and brightness on.
class ReadImage {
  const ReadImage(
      {required this.width, required this.height, required this.gray});

  final int width;
  final int height;
  final GrayImage gray;
}

class DeviceImageReader {
  Future<ReadImage> read(String path) async {
    final bytes = await File(path).readAsBytes();
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final width = descriptor.width;
    final height = descriptor.height;
    // decode small: faster, and noise does not count as detail
    final codec = await descriptor.instantiateCodec(
      targetWidth: width < CaptureThresholds.analysisWidth
          ? width
          : CaptureThresholds.analysisWidth,
    );
    final frame = await codec.getNextFrame();
    final data =
        await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final w = frame.image.width;
    final h = frame.image.height;
    final rgba = data!.buffer.asUint8List();
    final gray = Uint8List(w * h);
    for (var i = 0; i < w * h; i++) {
      gray[i] = (0.299 * rgba[i * 4] +
              0.587 * rgba[i * 4 + 1] +
              0.114 * rgba[i * 4 + 2])
          .round();
    }
    frame.image.dispose();
    codec.dispose();
    descriptor.dispose();
    buffer.dispose();
    return ReadImage(width: width, height: height, gray: GrayImage(w, h, gray));
  }
}
