import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/repositories/customers_repository.dart';

class WatchCustomersUseCase {
  WatchCustomersUseCase({required this.repository});

  final CustomersRepository repository;

  Stream<List<CustomerItem>> call(
          {String search = '', bool onlyOwing = false}) =>
      repository.watchCustomers(search: search, onlyOwing: onlyOwing);
}

class WatchCustomerUseCase {
  WatchCustomerUseCase({required this.repository});

  final CustomersRepository repository;

  Stream<CustomerItem?> call(String id) => repository.watchCustomer(id);
}
