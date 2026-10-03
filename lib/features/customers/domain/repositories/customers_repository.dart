import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';

abstract class CustomersRepository {
  /// Customers, the one with the latest entry first. [search] matches name or phone; [onlyOwing] keeps those who owe.
  Stream<List<CustomerItem>> watchCustomers(
      {String search = '', bool onlyOwing = false});

  /// One customer, kept current; `null` if it does not exist (any more).
  Stream<CustomerItem?> watchCustomer(String id);
}
