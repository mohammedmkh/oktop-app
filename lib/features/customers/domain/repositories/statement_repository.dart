import 'package:oktop_app/features/customers/domain/entities/statement_document.dart';

/// Makes the statement's PDF on the phone.
abstract class StatementRepository {
  /// Writes the file and returns its path.
  Future<String> write(StatementDocument document);
}
