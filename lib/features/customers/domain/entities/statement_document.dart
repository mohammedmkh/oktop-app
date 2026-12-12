import 'package:oktop_app/features/customers/domain/logic/statement.dart';

/// The words of a statement, already in the reader's language (the screen owns the translation files).
class StatementLabels {
  const StatementLabels({
    required this.title,
    required this.issued,
    required this.person,
    required this.period,
    required this.periodText,
    required this.date,
    required this.description,
    required this.debt,
    required this.paid,
    required this.balance,
    required this.debtWord,
    required this.paidWord,
    required this.opening,
    required this.total,
    required this.due,
    required this.credit,
    required this.footer,
  });

  final String title;
  final String issued;

  /// «الزبون» or «التاجر».
  final String person;
  final String period;
  final String periodText;
  final String date;
  final String description;

  /// The column titles of what raises the balance and what lowers it.
  final String debt;
  final String paid;
  final String balance;

  /// What a row of each kind is called in the description column.
  final String debtWord;
  final String paidWord;
  final String opening;
  final String total;

  /// The closing line when he owes, and when he has paid more than he owed.
  final String due;
  final String credit;
  final String footer;
}

class StatementDocument {
  const StatementDocument({
    required this.business,
    required this.personName,
    required this.personPhone,
    required this.issuedOn,
    required this.labels,
    required this.currencies,
  });

  final String business;
  final String personName;
  final String personPhone;
  final String issuedOn;
  final StatementLabels labels;
  final List<CurrencyStatement> currencies;
}
