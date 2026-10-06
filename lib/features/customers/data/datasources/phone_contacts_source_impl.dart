import 'package:dartz/dartz.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/customers/domain/entities/picked_contact.dart';
import 'package:oktop_app/features/customers/domain/repositories/phone_contacts_source.dart';

/// The phone's contact picker (`flutter_contacts`). Asks for the contacts permission the first time.
class PhoneContactsSourceImpl extends PhoneContactsSource {
  @override
  Future<Either<Failure, PickedContact?>> pick() async {
    try {
      final status =
          await FlutterContacts.permissions.request(PermissionType.read);
      if (status != PermissionStatus.granted &&
          status != PermissionStatus.limited) {
        return Left(Failure(code: 'CONTACTS_DENIED'));
      }
      final contact = await FlutterContacts.native
          .showPicker(properties: {ContactProperty.phone});
      if (contact == null) return const Right(null);
      return Right(PickedContact(
        name: contact.displayName ?? '',
        phone: contact.phones.isEmpty ? '' : contact.phones.first.number,
      ));
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }
}
