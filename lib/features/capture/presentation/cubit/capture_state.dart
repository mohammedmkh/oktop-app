import 'package:oktop_app/features/capture/domain/entities/page_check.dart';

class CaptureState {}

final class CaptureInitial extends CaptureState {}

/// The camera (or the gallery) is open.
final class CaptureScanningState extends CaptureState {}

/// The page is being checked on the phone.
final class CaptureCheckingState extends CaptureState {}

/// The phone doubts the page: the user decides to retake it or use it anyway.
final class CaptureNeedsDecisionState extends CaptureState {
  final String path;
  final PageCheck check;

  CaptureNeedsDecisionState({required this.path, required this.check});
}

/// The page is being shrunk for the upload.
final class CapturePreparingState extends CaptureState {}

/// The page is ready to upload.
final class CaptureReadyState extends CaptureState {
  final PreparedPage page;

  CaptureReadyState({required this.page});
}

final class CaptureFailureState extends CaptureState {
  /// The failure's code (see `CaptureTexts.failure`).
  final String code;

  CaptureFailureState({required this.code});
}
