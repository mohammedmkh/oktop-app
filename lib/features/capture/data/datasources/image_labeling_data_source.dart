import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:oktop_app/features/capture/domain/logic/capture_thresholds.dart';
import 'package:oktop_app/features/capture/domain/logic/page_content_gate.dart';

/// ML Kit's on-device classifier (the base model ships inside the app, no network).
class ImageLabelingDataSource {
  ImageLabelingDataSource()
      : _labeler = ImageLabeler(
          options: ImageLabelerOptions(
              confidenceThreshold: CaptureThresholds.labelFloor),
        );

  final ImageLabeler _labeler;

  Future<List<LabelScore>> label(String path) async {
    final labels = await _labeler.processImage(InputImage.fromFilePath(path));
    return labels.map((l) => LabelScore(l.label, l.confidence)).toList();
  }

  Future<void> close() => _labeler.close();
}
