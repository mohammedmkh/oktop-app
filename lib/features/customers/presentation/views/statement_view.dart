import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/functions/open_link.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/entities/statement_document.dart';
import 'package:oktop_app/features/customers/domain/logic/statement.dart';
import 'package:oktop_app/features/customers/presentation/cubit/statement_cubit.dart';
import 'package:oktop_app/features/customers/presentation/cubit/statement_state.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/sync/presentation/cubit/personal_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

/// What the customer's page hands to this screen: the person, and the statement as a WhatsApp text message.
typedef StatementArgs = ({CustomerItem person, String text});

/// «كشف حساب»: choose the period, prepare the PDF, send or open it.
class StatementView extends StatelessWidget {
  const StatementView({super.key, required this.args});

  final StatementArgs args;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('${t.statementTitle} · ${args.person.name}',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: BlocBuilder<StatementCubit, StatementState>(
          builder: (context, state) => switch (state.step) {
            StatementStep.choosing => _Choose(state: state, args: args),
            StatementStep.preparing => _Preparing(state: state),
            StatementStep.ready => _Ready(state: state),
          },
        ),
      ),
    );
  }
}

class _Choose extends StatelessWidget {
  const _Choose({required this.state, required this.args});

  final StatementState state;
  final StatementArgs args;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<StatementCubit>();
    final business = context.watch<BusinessInfoCubit>().state?.name ?? '';
    final person = args.person;

    Future<void> pick(String? current, ValueChanged<DateTime> set,
        {DateTime? first, DateTime? last}) async {
      final lastDate = last ?? DateTime.parse(cubit.today);
      final picked = await showDatePicker(
        context: context,
        initialDate: DateTime.tryParse(current ?? '') ?? lastDate,
        firstDate: first ?? StatementCubit.firstDate,
        lastDate: lastDate,
      );
      if (picked != null) set(picked);
    }

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final (preset, label) in [
              (StatementPreset.month, t.statementLastMonth),
              (StatementPreset.quarter, t.statementThreeMonths),
              (StatementPreset.all, t.statementAll),
            ])
              ChoiceChip(
                label: Text(label),
                selected: state.preset == preset,
                showCheckmark: false,
                selectedColor: AppColors.ink,
                backgroundColor: AppColors.card,
                labelStyle: TextStyle(
                    color:
                        state.preset == preset ? Colors.white : AppColors.ink),
                onSelected: (_) => cubit.choose(preset),
              ),
          ],
        ),
        const SizedBox(height: 6),
        _DateField(
          label: t.statementFrom,
          value: state.from ?? t.statementFromStart,
          onTap: () =>
              pick(state.from, cubit.setFrom, last: DateTime.parse(state.to)),
        ),
        _DateField(
          label: t.statementTo,
          value: state.to,
          onTap: () => pick(state.to, cubit.setTo,
              first: DateTime.tryParse(state.from ?? '')),
        ),
        const SizedBox(height: 12),
        if (state.firstDayOnPhone.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
                color: AppColors.brandSoft,
                borderRadius: BorderRadius.circular(12)),
            child: Text(
                state.needsInternet
                    ? t.statementNeedsInternet
                    : t.statementOnPhone,
                style: const TextStyle(fontSize: 13, color: AppColors.ink2)),
          ),
        if (state.failureCode != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(t.failureText(Failure(code: state.failureCode!)),
                style: const TextStyle(color: AppColors.expense)),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => cubit.prepare(
              person,
              (currencies) =>
                  _document(t, cubit, person, business, currencies)),
          child: Text(t.statementPrepare),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => OpenLink.whatsapp(args.text, phone: person.phone),
          child: Text(t.statementAsText,
              style: const TextStyle(decoration: TextDecoration.underline)),
        ),
      ],
    );
  }

  /// The words of the PDF, in the app's language, for the chosen period.
  static StatementDocument _document(
      AppLocalizations t,
      StatementCubit cubit,
      CustomerItem person,
      String business,
      List<CurrencyStatement> currencies) {
    final from = cubit.state.from;
    final to = cubit.state.to;
    final trader = person.isTrader;
    return StatementDocument(
      business: business,
      personName: person.name,
      personPhone: person.phone,
      issuedOn: cubit.today,
      currencies: currencies,
      labels: StatementLabels(
        title: t.statementTitle,
        issued: t.statementIssued(cubit.today),
        person: getIt<PersonalCubit>().state
            ? t.kindPersonP
            : (trader ? t.kindTrader : t.kindCustomer),
        period: t.statementPeriod,
        periodText: from == null
            ? t.statementPeriodAll(to)
            : t.statementPeriodRange(from, to),
        date: t.statementDate,
        description: t.statementDescription,
        debt: trader ? t.traderBought : t.statementDebt,
        paid: trader ? t.traderPaid : t.customerPaid,
        balance: t.balanceAfter,
        debtWord: trader ? t.traderBought : t.customerTook,
        paidWord: trader ? t.traderPaid : t.customerPaid,
        opening: t.statementOpening,
        total: t.statementPeriodTotal,
        due: trader ? t.statementDueTrader(to) : t.statementDue(to),
        credit: trader ? t.statementCreditTrader : t.statementCredit,
        footer: t.statementFooter,
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField(
      {required this.label, required this.value, required this.onTap});

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        color: AppColors.card,
        margin: const EdgeInsets.only(top: 8),
        child: ListTile(
          onTap: onTap,
          title: Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.ink3)),
          subtitle: Text(value,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink)),
          trailing: const Icon(Icons.calendar_today_outlined, size: 20),
        ),
      );
}

class _Preparing extends StatelessWidget {
  const _Preparing({required this.state});

  final StatementState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 18),
          Text(t.statementPreparing,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          if (state.total > 0) ...[
            const SizedBox(height: 12),
            SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                    value: state.done / state.total, minHeight: 7)),
            const SizedBox(height: 8),
            Text(t.statementProgress(state.done, state.total),
                style: const TextStyle(fontSize: 12.5, color: AppColors.ink2)),
          ],
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: () => context.read<StatementCubit>().back(),
            child: Text(t.cancel),
          ),
        ],
      ),
    );
  }
}

class _Ready extends StatelessWidget {
  const _Ready({required this.state});

  final StatementState state;

  /// The share sheet, when the phone has no app that takes the file directly.
  Future<void> _share(String path) => SharePlus.instance
      .share(ShareParams(files: [XFile(path, mimeType: 'application/pdf')]));

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final path = state.path!;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Spacer(),
          const Icon(Icons.check_circle, size: 64, color: AppColors.income),
          const SizedBox(height: 12),
          Text(t.statementReady,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.income)),
          const SizedBox(height: 6),
          Text(
              state.from == null
                  ? t.statementPeriodAll(state.to)
                  : t.statementPeriodRange(state.from!, state.to),
              style: const TextStyle(fontSize: 13, color: AppColors.ink2)),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style:
                  FilledButton.styleFrom(backgroundColor: AppColors.whatsapp),
              onPressed: () async {
                if (!await OpenLink.pdf(path, whatsapp: true)) {
                  await _share(path);
                }
              },
              child: Text(t.statementSendWhatsapp),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () async {
                if (!await OpenLink.pdf(path)) await _share(path);
              },
              child: Text(t.statementOpen),
            ),
          ),
          TextButton(
            onPressed: () => context.read<StatementCubit>().back(),
            child: Text(t.statementAnother),
          ),
        ],
      ),
    );
  }
}
