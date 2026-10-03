import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:oktop_app/features/capture/data/datasources/capture_device_exception.dart';
import 'package:oktop_app/features/capture/domain/entities/page_check.dart';
import 'package:oktop_app/features/capture/domain/logic/capture_thresholds.dart';
import 'package:oktop_app/features/capture/domain/logic/upload_size.dart';

/// Shrinks a scanned page to what the server takes: JPEG, long side about 1600 px, at most 5 MB.
class ImageCompressDataSource {
  Future<PreparedPage> prepare(String path,
      {required int width, required int height}) async {
    final size = uploadSize(width, height);
    final dir = await Directory.systemTemp.createTemp('oktop_page_');
    for (final quality in CaptureThresholds.uploadQualities) {
      final file = await FlutterImageCompress.compressAndGetFile(
        path,
        '${dir.path}/page_$quality.jpg',
        minWidth: size.width,
        minHeight: size.height,
        quality: quality,
        format: CompressFormat.jpeg,
      );
      if (file == null) continue;
      final bytes = await file.length();
      if (bytes <= CaptureThresholds.uploadMaxBytes) {
        return PreparedPage(
          path: file.path,
          sizeBytes: bytes,
          width: size.width,
          height: size.height,
        );
      }
    }
    throw CaptureDeviceException('image_too_large');
  }
}
