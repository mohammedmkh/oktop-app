import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/ledger_setup/domain/entities/ledger_setup_entities.dart';
import 'package:oktop_app/features/ledger_setup/domain/repositories/ledger_setup_repository.dart';

class CheckLedgerUseCase {
  CheckLedgerUseCase({required this.repository});

  final LedgerSetupRepository repository;

  Future<LedgerGate> call() => repository.gate();
}

class SetupLedgerUseCase {
  SetupLedgerUseCase({required this.repository});

  final LedgerSetupRepository repository;

  Future<Either<Failure, void>> call(SetupDraft draft) =>
      repository.setup(draft);
}
