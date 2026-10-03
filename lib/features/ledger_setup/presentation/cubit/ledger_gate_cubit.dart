import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/ledger_setup/domain/entities/ledger_setup_entities.dart';
import 'package:oktop_app/features/ledger_setup/domain/usecases/ledger_setup_usecases.dart';

/// Tells the signed-in app whether the vendor must set up the ledger first. Ask again after each sync.
class LedgerGateCubit extends Cubit<LedgerGate> {
  final CheckLedgerUseCase checkLedgerUseCase;

  LedgerGateCubit({required this.checkLedgerUseCase})
      : super(LedgerGate.unknown);

  Future<void> check() async => emit(await checkLedgerUseCase());
}
