import 'package:oktop_app/features/home/domain/entities/cash_figure.dart';
import 'package:oktop_app/features/home/domain/repositories/cash_repository.dart';

class WatchCashUseCase {
  WatchCashUseCase({required this.repository});

  final CashRepository repository;

  Stream<List<CashFigure>> call() => repository.watchCash();
}
