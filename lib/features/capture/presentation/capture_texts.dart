import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_page.dart';
import 'package:oktop_app/features/capture/domain/entities/page_check.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The texts of the capture screen that depend on a value (a doubt, a failure code).
extension CaptureTexts on AppLocalizations {
  String doubt(PageDoubt d) => switch (d) {
        PageDoubt.notAPage => doubtNotAPage,
        PageDoubt.maybeNotAPage => doubtMaybeNotAPage,
        PageDoubt.blurry => doubtBlurry,
        PageDoubt.dark => doubtDark,
        PageDoubt.tooSmall => doubtTooSmall,
      };

  /// The message for a failure code from the device (see `CaptureDeviceException`).
  String failure(String code) => switch (code) {
        'permission_denied' => failurePermissionDenied,
        'image_too_large' => failureImageTooLarge,
        _ => failureGeneric,
      };

  /// The message for a failed upload or a failed page action (a server code, or a network one).
  String pageFailure(String code) => switch (code) {
        'LIMIT_EXCEEDED' => errCaptureLimit,
        'LIMIT_DAILY' => errCaptureLimitDaily,
        'FEATURE_NOT_IN_PLAN' => errCaptureNotInPlan,
        'CAPTURE_DISABLED' => errCaptureDisabled,
        'capture_not_ready' => errNotReady,
        _ => failureText(Failure(code: code)),
      };

  String pageStatus(CaptureStatus s) => switch (s) {
        CaptureStatus.queued => pageStatusQueued,
        CaptureStatus.processing => pageStatusProcessing,
        CaptureStatus.ready => pageStatusReady,
        CaptureStatus.failed => pageStatusFailed,
        CaptureStatus.committed => pageStatusCommitted,
        CaptureStatus.undone => pageStatusUndone,
        CaptureStatus.discarded => pageStatusDiscarded,
      };
}
