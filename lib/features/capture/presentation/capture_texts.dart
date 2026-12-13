import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_page.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The texts of the capture screens that depend on a value (a status, a failure code).
extension CaptureTexts on AppLocalizations {
  /// The message for a failed send or page action (a server code, or a network one).
  String pageFailure(String code) => switch (code) {
        'LIMIT_EXCEEDED' => errCaptureLimit,
        'LIMIT_DAILY' => errCaptureLimitDaily,
        'FEATURE_NOT_IN_PLAN' => errCaptureNotInPlan,
        'CAPTURE_DISABLED' => errCaptureDisabled,
        'capture_not_ready' => errNotReady,
        'PHOTO_FAILED' => failureGeneric,
        _ => failureText(Failure(code: code)),
      };

  String pageStatus(CapturePage page) => switch (page.status) {
        CaptureStatus.waiting => pageStatusWaiting,
        CaptureStatus.queued => pageStatusQueued,
        CaptureStatus.processing => pageStatusProcessing,
        CaptureStatus.ready => pageStatusReady,
        CaptureStatus.failed => page.errorCode == 'NOT_A_NOTEBOOK'
            ? pageStatusNotNotebook
            : pageStatusFailed,
        CaptureStatus.committed => pageStatusCommitted,
        CaptureStatus.undone => pageStatusUndone,
        CaptureStatus.discarded => pageStatusDiscarded,
      };
}
