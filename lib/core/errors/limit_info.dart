import 'package:oktop_app/core/errors/failure.dart';

/// A plan limit the vendor has reached (`ENTRIES_LIMIT`): how many, and the number to turn to.
class LimitInfo {
  const LimitInfo({required this.limit, required this.whatsapp});

  final int limit;

  /// The operator's WhatsApp number (digits with the country code); empty = none given.
  final String whatsapp;

  /// The limit a failure carries, or `null` when it is not a limit failure.
  static LimitInfo? of(Failure f) => f.code == 'ENTRIES_LIMIT'
      ? LimitInfo(
          limit: (f.extensions['limit'] as num?)?.toInt() ?? 0,
          whatsapp: f.extensions['whatsapp']?.toString() ?? '',
        )
      : null;
}
