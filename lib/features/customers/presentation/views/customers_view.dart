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
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 16),
            child: Center(child: SyncStatusChip()),
          ),
        ],
      ),
      body: BlocBuilder<CustomersListCubit, CustomersListState>(
        builder: (context, state) {
          final cubit = context.read<CustomersListCubit>();
          return Column(
            children: [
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

/// "owes 300.00 ILS" in red, "settled" in green, "credit ..." in indigo.
class StandingText extends StatelessWidget {
  const StandingText({super.key, required this.customer, this.large = false});

  final CustomerItem customer;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final amount =
        '${Money.format(customer.balance.abs(), exponent: customer.exponent)} ${customer.currency}';
    final (text, color) = switch (customer.standing) {
      CustomerStanding.owes => (t.customerOwes(amount), AppColors.debt),
      CustomerStanding.credit => (
          t.customerCredit(amount),
          Theme.of(context).colorScheme.primary
        ),
      CustomerStanding.settled => (t.customerSettled, AppColors.confirmed),
    };
    return Text(
      text,
      style: (large
              ? Theme.of(context).textTheme.headlineSmall
              : Theme.of(context).textTheme.titleSmall)
          ?.copyWith(color: color, fontWeight: FontWeight.w700),
    );
  }
}
