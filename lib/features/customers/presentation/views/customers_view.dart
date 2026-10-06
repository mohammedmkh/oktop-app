import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:oktop_app/features/sync/presentation/widgets/sync_status_chip.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The customers of a debts ledger with what each owes. The balances come from the server with each customer.
class CustomersView extends StatelessWidget {
  const CustomersView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.customersTitle),
        actions: [
          IconButton(
            tooltip: t.remindersTitle,
            icon: const Icon(Icons.notifications_none),
            onPressed: () => context.push('/reminders'),
          ),
          const Padding(
            padding: EdgeInsetsDirectional.only(end: 16),
            child: Center(child: SyncStatusChip()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/customers/new'),
        icon: const Icon(Icons.person_add_alt),
        label: Text(t.addCustomerTitle),
      ),
      body: BlocBuilder<CustomersListCubit, CustomersListState>(
        builder: (context, state) {
          final cubit = context.read<CustomersListCubit>();
          return Column(
            children: [
              _OwedTotals(customers: state.customers),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44)),
                  onPressed: () => context.push('/entries/new?kind=debt'),
                  icon: const Icon(Icons.add),
                  label: Text(t.customersAddDebt),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  onChanged: cubit.setSearch,
                  decoration: InputDecoration(
                    hintText: t.ledgerSearch,
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FilterChip(
                    label: Text(t.customersOnlyOwing),
                    selected: state.onlyOwing,
                    onSelected: cubit.setOnlyOwing,
                  ),
                ),
              ),
              Expanded(child: _list(context, state, t)),
            ],
          );
        },
      ),
    );
  }

  Widget _list(
      BuildContext context, CustomersListState state, AppLocalizations t) {
    final customers = state.customers;
    if (customers == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (customers.isEmpty) return Center(child: Text(t.customersEmpty));
    return ListView.separated(
      itemCount: customers.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final c = customers[i];
        return ListTile(
          title: Text(c.name),
          subtitle: c.phone.isEmpty ? null : Text(c.phone),
          trailing: StandingText(customer: c),
          onTap: () => context.push('/customers/${c.id}'),
        );
      },
    );
  }
}

/// The total owed to the vendor, one figure per currency (never added across currencies).
class _OwedTotals extends StatelessWidget {
  const _OwedTotals({required this.customers});

  final List<CustomerItem>? customers;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final totals = <String, (int, int)>{}; // currency -> (amount, exponent)
    for (final c in customers ?? const <CustomerItem>[]) {
      for (final b in c.owed) {
        final old = totals[b.currency];
        totals[b.currency] = ((old?.$1 ?? 0) + b.amount, b.exponent);
      }
    }
    if (totals.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Text(t.customersOwedToYou,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: AppColors.brand)),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final e in totals.entries)
                    Text(
                      '${Money.format(e.value.$1, exponent: e.value.$2)} ${e.key}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.accent, fontWeight: FontWeight.w700),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What a customer owes, one line per currency ("owes 115.00 ILS", "owes 20.00 USD"); "no debts" when settled and
/// "credit ..." when they paid more. Calm colors: a debt is the bronze accent (money to collect), a credit the income
/// green, settled is grey.
class StandingText extends StatelessWidget {
  const StandingText({super.key, required this.customer, this.large = false});

  final CustomerItem customer;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final style = large
        ? Theme.of(context).textTheme.headlineSmall
        : Theme.of(context).textTheme.titleSmall;
    Widget line(String text, Color color) => Text(
          text,
          style: style?.copyWith(color: color, fontWeight: FontWeight.w700),
        );
    if (customer.balances.isEmpty) {
      return line(t.customerSettled, Colors.grey.shade600);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final b in customer.balances)
          line(
            b.amount > 0
                ? t.customerOwes(
                    '${Money.format(b.amount, exponent: b.exponent)} ${b.currency}')
                : t.customerCredit(
                    '${Money.format(b.amount.abs(), exponent: b.exponent)} ${b.currency}'),
            b.amount > 0 ? AppColors.accent : AppColors.income,
          ),
      ],
    );
  }
}
