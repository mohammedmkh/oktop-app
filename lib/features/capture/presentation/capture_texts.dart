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
}
