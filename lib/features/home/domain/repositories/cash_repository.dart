import 'package:oktop_app/features/home/domain/entities/cash_figure.dart';

abstract class CashRepository {
  /// The cash per currency, kept current: the server's figures from the last sync plus what the phone has recorded
  /// since and not sent yet. The business's currencies come first (the default first), then any other with cash.
  /// A debt is not cash; a repayment is.
  Stream<List<CashFigure>> watchCash();
}
