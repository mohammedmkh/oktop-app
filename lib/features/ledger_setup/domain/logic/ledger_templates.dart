import 'package:oktop_app/features/ledger_setup/domain/entities/ledger_setup_entities.dart';

/// A default column the setup screen starts from.
class TemplateColumn {
  const TemplateColumn(this.key, this.labelAr,
      {required this.required, required this.removable});

  final String key;
  final String labelAr;

  /// A value must be given: the column can never be hidden.
  final bool required;

  /// The vendor may hide it.
  final bool removable;
}

/// How many extra text columns a ledger may have.
const maxExtraColumns = 7;

/// The longest label of a column (the server rejects more).
const maxColumnLabel = 60;

/// The default columns of each type, in display order. They mirror the backend's templates
/// (`backend/src/modules/ledger/ledger-templates.ts`): the server is the judge, so keep the two in step.
const ledgerTemplates = <LedgerType, List<TemplateColumn>>{
  LedgerType.payments: [
    TemplateColumn('name', 'الاسم', required: false, removable: true),
    TemplateColumn('phone', 'رقم الجوال', required: false, removable: true),
    TemplateColumn('amount', 'المبلغ', required: true, removable: false),
    TemplateColumn('channel', 'القناة', required: false, removable: true),
    TemplateColumn('note', 'ملاحظة', required: false, removable: true),
    TemplateColumn('date', 'التاريخ', required: true, removable: false),
  ],
  LedgerType.debts: [
    TemplateColumn('name', 'الاسم', required: true, removable: false),
    TemplateColumn('phone', 'رقم الجوال', required: false, removable: true),
    TemplateColumn('amount', 'المبلغ', required: true, removable: false),
    TemplateColumn('note', 'ملاحظة', required: false, removable: true),
    TemplateColumn('date', 'التاريخ', required: true, removable: false),
  ],
};
