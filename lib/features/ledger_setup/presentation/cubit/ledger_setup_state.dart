import 'package:oktop_app/features/ledger_setup/domain/entities/ledger_setup_entities.dart';
import 'package:oktop_app/features/ledger_setup/domain/logic/ledger_templates.dart';

/// An extra text column being typed; [id] only keeps the row's text field stable while others are added or removed.
class ExtraDraft {
  const ExtraDraft(this.id, this.label);

  final int id;
  final String label;
}

/// Everything the setup screen holds: the type, the names, what is hidden, the extra columns.
class LedgerSetupState {
  const LedgerSetupState({
    this.type,
    this.showTime = false,
    this.renamed = const {},
    this.hidden = const {},
    this.extra = const [],
    this.submitting = false,
    this.failureCode,
    this.done = false,
  });

  /// `null` = the vendor has not chosen yet (the first step).
  final LedgerType? type;
  final bool showTime;
  final Map<String, String> renamed;
  final Set<String> hidden;
  final List<ExtraDraft> extra;
  final bool submitting;
  final String? failureCode;
  final bool done;

  String labelOf(TemplateColumn c) => renamed[c.key] ?? c.labelAr;

  bool get canAddExtra => extra.length < maxExtraColumns;

  bool _validLabel(String s) {
    final t = s.trim();
    return t.isNotEmpty && t.length <= maxColumnLabel;
  }

  /// Every shown column has a usable name, and so has every extra one.
  bool get canSubmit {
    final t = type;
    if (t == null || submitting) return false;
    final defaultsOk = ledgerTemplates[t]!
        .where((c) => !hidden.contains(c.key))
        .every((c) => _validLabel(labelOf(c)));
    return defaultsOk && extra.every((e) => _validLabel(e.label));
  }

  LedgerSetupState copyWith({
    LedgerType? type,
    bool clearType = false,
    bool? showTime,
    Map<String, String>? renamed,
    Set<String>? hidden,
    List<ExtraDraft>? extra,
    bool? submitting,
    String? failureCode,
    bool clearFailure = false,
    bool? done,
  }) =>
      LedgerSetupState(
        type: clearType ? null : (type ?? this.type),
        showTime: showTime ?? this.showTime,
        renamed: renamed ?? this.renamed,
        hidden: hidden ?? this.hidden,
        extra: extra ?? this.extra,
        submitting: submitting ?? this.submitting,
        failureCode: clearFailure ? null : (failureCode ?? this.failureCode),
        done: done ?? this.done,
      );
}
