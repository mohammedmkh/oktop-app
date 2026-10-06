import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';

abstract class CustomersRepository {
  /// Customers, the one with the latest entry first. [search] matches name or phone; [onlyOwing] keeps those who owe.
  Stream<List<CustomerItem>> watchCustomers(
      {String search = '', bool onlyOwing = false});

  /// One customer, kept current; `null` if it does not exist (any more).
  Stream<CustomerItem?> watchCustomer(String id);

  /// A new customer, written on the phone and queued to be sent. A customer with the same phone number already exists:
  /// no second one is made, its id is returned. Right = the id.
  Future<Either<Failure, String>> addCustomer(
      {required String name, String phone = ''});
}
