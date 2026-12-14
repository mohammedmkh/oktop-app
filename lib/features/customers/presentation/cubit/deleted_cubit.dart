import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/customers/domain/entities/deleted_person.dart';
import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';

/// «المحذوفين»: who was deleted, and bringing one back. `null` until the first read.
class DeletedCubit extends Cubit<List<DeletedPerson>?> {
  DeletedCubit({
    required WatchDeletedUseCase watchDeletedUseCase,
    required this.restoreCustomerUseCase,
  }) : super(null) {
    _people = watchDeletedUseCase().listen(emit);
  }

  final RestoreCustomerUseCase restoreCustomerUseCase;
  late final StreamSubscription<List<DeletedPerson>> _people;

  /// `null` when it was done.
  Future<Failure?> restore(String id) async =>
      (await restoreCustomerUseCase(id)).fold((f) => f, (_) => null);

  @override
  Future<void> close() {
    _people.cancel();
    return super.close();
  }
}
