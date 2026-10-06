import 'package:oktop_app/l10n/app_localizations.dart';

/// Texts of an entry's status and kind.
extension EntriesTexts on AppLocalizations {
  String entryStatus(String status) => switch (status) {
        'confirmed' => reviewStatusConfirmed,
        'debt' => reviewStatusDebt,
        'void' => entryVoid,
        _ => reviewStatusUnverified,
      };

  String entryKind(String kind) => switch (kind) {
        'debt' => entryKindDebt,
        'repayment' => entryKindRepayment,
        'expense' => entryKindExpense,
        _ => '',
      };
}
