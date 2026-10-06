import 'package:oktop_app/l10n/app_localizations.dart';

/// Texts of an entry's kind (the app has no entry status: what is saved is confirmed).
extension EntriesTexts on AppLocalizations {
  String entryKind(String kind) => switch (kind) {
        'debt' => entryKindDebt,
        'repayment' => entryKindRepayment,
        'expense' => entryKindExpense,
        _ => '',
      };
}
