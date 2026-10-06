import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/customers/domain/entities/picked_contact.dart';

/// The phone's own contacts, one at a time (the vendor picks; nothing is read in bulk).
abstract class PhoneContactsSource {
  /// Opens the phone's contact picker. `Right(null)` = the vendor closed it without choosing.
  /// Failure codes: `CONTACTS_DENIED` (the permission was refused), `UNKNOWN`.
  Future<Either<Failure, PickedContact?>> pick();
}
