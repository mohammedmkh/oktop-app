import 'package:oktop_app/features/customers/domain/entities/deleted_person.dart';
import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/repositories/customers_repository.dart';

class WatchCustomersUseCase {
  WatchCustomersUseCase({required this.repository});

  final CustomersRepository repository;

  Stream<List<CustomerItem>> call(
          {String search = '', bool onlyOwing = false, String? kind}) =>
      repository.watchCustomers(
          search: search, onlyOwing: onlyOwing, kind: kind);
}

class WatchCustomerUseCase {
  WatchCustomerUseCase({required this.repository});

  final CustomersRepository repository;

  Stream<CustomerItem?> call(String id) => repository.watchCustomer(id);
}

class AddCustomerUseCase {
  AddCustomerUseCase({required this.repository});

  final CustomersRepository repository;

  Future<Either<Failure, String>> call(
          {required String name,
          String phone = '',
          String kind = 'customer'}) =>
      repository.addCustomer(name: name, phone: phone, kind: kind);
}

class EditCustomerUseCase {
  EditCustomerUseCase({required this.repository});

  final CustomersRepository repository;

  Future<Either<Failure, void>> call(String id,
          {required String name, required String phone}) =>
      repository.editCustomer(id, name: name, phone: phone);
}

class FindLookalikesUseCase {
  FindLookalikesUseCase({required this.repository});

  final CustomersRepository repository;

  Future<({List<String> sameName, List<String> samePhone})> call(String id,
          {required String name, required String phone}) =>
      repository.lookalikes(id, name: name, phone: phone);
}

class DeleteCustomerUseCase {
  DeleteCustomerUseCase({required this.repository});

  final CustomersRepository repository;

  Future<Either<Failure, void>> call(String id) =>
      repository.deleteCustomer(id);
}

class RestoreCustomerUseCase {
  RestoreCustomerUseCase({required this.repository});

  final CustomersRepository repository;

  Future<Either<Failure, void>> call(String id) =>
      repository.restoreCustomer(id);
}

class WatchDeletedUseCase {
  WatchDeletedUseCase({required this.repository});

  final CustomersRepository repository;

  Stream<List<DeletedPerson>> call() => repository.watchDeleted();
}
