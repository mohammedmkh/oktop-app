import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';

/// A customer or trader who was deleted, and what was written off with them (Z236).
class DeletedPerson {
  const DeletedPerson({
    required this.id,
    required this.name,
    required this.phone,
    required this.isTrader,
    required this.deletedAt,
    required this.closed,
  });

  final String id;
  final String name;
  final String phone;
  final bool isTrader;

  /// In the phone's time.
  final DateTime deletedAt;

  /// Per currency, signed: positive was lost (they owed), negative was kept (the business owed them).
  final List<CurrencyAmount> closed;
}
