import 'package:oktop_app/features/capture/domain/entities/page_check.dart';
import 'package:oktop_app/features/capture/domain/logic/capture_thresholds.dart';

/// One label the on-device classifier gave a picture, with how sure it is (0 to 1).
class LabelScore {
  const LabelScore(this.label, this.confidence);

  final String label;
  final double confidence;
}

/// Decides from the classifier's labels whether a picture looks like a page. Pure: no phone, no network.
/// Returns `null` when it does (nothing to doubt).
PageDoubt? judgeContent(List<LabelScore> labels) {
  double paper = 0;
  var vetoed = false;
  for (final l in labels) {
    final name = l.label.toLowerCase();
    if (name == 'paper' && l.confidence > paper) paper = l.confidence;
    if (CaptureThresholds.vetoLabels.contains(name) &&
        l.confidence >= CaptureThresholds.vetoConfidence) {
      vetoed = true;
    }
  }
  if (paper >= CaptureThresholds.paperClear) return null;
  if (vetoed || paper < CaptureThresholds.paperPossible) {
    return PageDoubt.notAPage;
  }
  return PageDoubt.maybeNotAPage;
}
