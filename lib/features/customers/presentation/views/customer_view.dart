import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:oktop_app/features/customers/presentation/views/customers_view.dart';
import 'package:oktop_app/features/entries/presentation/entries_texts.dart';
import 'package:oktop_app/features/reminders/presentation/views/reminder_section.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// One customer: the balance, the buttons to add a debt or record a repayment (all or part), and their entries.
class CustomerView extends StatelessWidget {
  const CustomerView({super.key});

  /// The entry form for this customer; [amount] (minor units) pre-fills a full repayment.
  static String _newEntry(CustomerItem c, String kind,
      {int? amount, String? currency}) {
    final q = Uri(queryParameters: {
      'kind': kind,
      'contact': c.id,
      'name': c.name,
      if (c.phone.isNotEmpty) 'phone': c.phone,
      if (amount != null) 'amount': '$amount',
      if (currency != null) 'currency': currency,
    }).query;
    return '/entries/new?$q';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<CustomerCubit, CustomerState>(
      builder: (context, state) {
        final c = state.customer;
        if (!state.loaded) {
          return Scaffold(
              appBar: AppBar(),
              body: const Center(child: CircularProgressIndicator()));
        }
        if (c == null) {
          return Scaffold(
              appBar: AppBar(), body: Center(child: Text(t.customersEmpty)));
        }
        final entries = state.entries ?? const [];
        return Scaffold(
          appBar: AppBar(title: Text(c.name)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (c.phone.isNotEmpty)
                Text(c.phone, textDirection: TextDirection.ltr),
              const SizedBox(height: 12),
              Card(
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.customerBalance,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      StandingText(customer: c, large: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (c.standing == CustomerStanding.owes) ...[
                ReminderSection(contactId: c.id),
                const SizedBox(height: 12),
              ],
              FilledButton.icon(
                onPressed: () => context.push(_newEntry(c, 'debt')),
                icon: const Icon(Icons.add),
                label: Text(t.entryNewDebt),
              ),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: () => context.push(_newEntry(c, 'repayment')),
                icon: const Icon(Icons.payments_outlined),
                label: Text(t.entryNewRepayment),
              ),
              // a full repayment per currency the customer owes in
              for (final b in c.owed) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => context.push(_newEntry(c, 'repayment',
                      amount: b.amount, currency: b.currency)),
                  icon: const Icon(Icons.done_all),
                  label: Text(
                      '${t.customerPayAll}  ${Money.format(b.amount, exponent: b.exponent)} ${b.currency}'),
                ),
              ],
              const SizedBox(height: 20),
              Text(t.customerEntries,
                  style: Theme.of(context).textTheme.titleMedium),
              for (final e in entries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                      '${e.entryKind == 'repayment' ? '-' : ''}${Money.format(e.amount, exponent: e.exponent)} ${e.currency}'),
                  subtitle:
                      Text('${e.businessDate}  •  ${t.entryKind(e.entryKind)}'),
                  onTap: () => context.push('/entries/${e.id}'),
                ),
              const SizedBox(height: 12),
              if (state.older == null)
                OutlinedButton.icon(
                  onPressed: state.olderLoading
                      ? null
                      : context.read<CustomerCubit>().loadOlder,
                  icon: state.olderLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.history),
                  label: Text(t.customerOlder),
                )
              else ...[
                Text(t.customerOlderTitle,
                    style: Theme.of(context).textTheme.titleSmall),
                for (final e in state.older!)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                        '${e.entryKind == 'repayment' ? '-' : ''}${Money.format(e.amount, exponent: e.exponent)} ${e.currency}'),
                    subtitle: Text(
                        '${e.businessDate}  •  ${t.entryKind(e.entryKind)}'),
                  ),
                if (state.olderHasMore)
                  TextButton(
                    onPressed: state.olderLoading
                        ? null
                        : context.read<CustomerCubit>().loadOlder,
                    child: Text(t.customerOlder),
                  ),
              ],
              if (state.olderFailureCode != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                      t.failureText(Failure(code: state.olderFailureCode!)),
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
                ),
            ],
          ),
        );
      },
    );
  }
}
