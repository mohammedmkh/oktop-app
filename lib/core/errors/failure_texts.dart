import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The message for a failure that comes from the server or the network, chosen by its stable code.
/// A feature with codes of its own handles those first and falls back to this.
extension FailureTexts on AppLocalizations {
  String failureText(Failure failure) {
    if (failure.code == 'VALIDATION_FAILED' &&
        failure.hasFieldError('device.id')) {
      return errDeviceTaken;
    }
    final text = _byCode(failure);
    // an unknown failure shows a short reference, so it can be found in the backend log
    final ref = failure.requestId;
    if (text == errGeneric && ref != null && ref.length >= 8) {
      return '$text (${ref.substring(0, 8)})';
    }
    return text;
  }

  String _byCode(Failure failure) => switch (failure.code) {
        'NETWORK_ERROR' => errNetwork,
        'TIMEOUT' => errTimeout,
        'INVALID_CREDENTIALS' => errInvalidCredentials,
        'TENANT_SUSPENDED' => errTenantSuspended,
        'LIMIT_EXCEEDED' => errDeviceLimit,
        'DEVICE_REVOKED' => errDeviceRevoked,
        'RATE_LIMITED' => errRateLimited,
        'TENANT_SELECTION_REQUIRED' => errTenantSelection,
        'UNSENT_DATA' => errUnsentData,
        'OTHER_BUSINESS_UNSENT' => errOtherBusinessUnsent(
            failure.extensions['business']?.toString() ?? ''),
        'SUBSCRIPTION_INACTIVE' => errSubscriptionInactive,
        'CLIENT_UPGRADE_REQUIRED' => errUpgradeRequired,
        _ => errGeneric,
      };
}
