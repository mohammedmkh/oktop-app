import 'package:oktop_app/features/customers/domain/entities/deleted_person.dart';
import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';

abstract class CustomersRepository {
  /// Customers, the one with the latest entry first. [search] matches name or phone; [onlyOwing] keeps those who owe.
  /// [kind] keeps the customers or the traders only (`null` = both).
  Stream<List<CustomerItem>> watchCustomers(
      {String search = '', bool onlyOwing = false, String? kind});

  /// One customer, kept current; `null` if it does not exist (any more).
  Stream<CustomerItem?> watchCustomer(String id);

  /// A new customer, written on the phone and queued to be sent. A customer with the same phone number already exists:
  /// no second one is made, its id is returned. Right = the id.
  /// [kind] is `customer` or `trader`; it never changes afterwards.
  Future<Either<Failure, String>> addCustomer(
      {required String name, String phone = '', String kind = 'customer'});

  /// A new name or phone for a person (Z230), written on the phone and queued to be sent. Only what changed is sent.
  Future<Either<Failure, void>> editCustomer(String id,
      {required String name, required String phone});

  /// The others already called [name] or using [phone] (the same last nine digits), to warn before saving; never refused.
  Future<({List<String> sameName, List<String> samePhone})> lookalikes(
      String id,
      {required String name,
      required String phone});

  /// Removes a customer or trader from the phone's lists. Soft: the server keeps the person and every entry.
  Future<Either<Failure, void>> deleteCustomer(String id);

  /// Brings back a deleted person: the undo of [deleteCustomer], or one picked from [watchDeleted].
  Future<Either<Failure, void>> restoreCustomer(String id);

  /// Who was deleted, newest first, as of the last sync (without those brought back here since).
  Stream<List<DeletedPerson>> watchDeleted();
}
