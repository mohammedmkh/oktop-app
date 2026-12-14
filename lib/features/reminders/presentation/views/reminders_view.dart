import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/functions/open_link.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/reminders/domain/entities/reminder.dart';
import 'package:oktop_app/features/reminders/domain/logic/reminder_days.dart';
import 'package:oktop_app/features/reminders/presentation/cubit/reminders_cubit.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Debt collection: the customers to remind, in three tabs (soon, today, old). Local to the phone.
class RemindersView extends StatelessWidget {
  const RemindersView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 3,
      initialIndex: 1,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.remindersTitle),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: AppColors.accent,
            tabs: [
              Tab(text: t.remindersSoon),
              Tab(text: t.remindersToday),
              Tab(text: t.remindersOld),
            ],
          ),
        ),
        body: BlocBuilder<RemindersCubit, RemindersState>(
          builder: (context, state) {
            if (state.reminders == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final now = context.read<RemindersCubit>().clock();
            return TabBarView(
              children: [
                _List(items: state.of(ReminderWhen.soon, now)),
                _List(items: state.of(ReminderWhen.today, now)),
                _List(items: state.of(ReminderWhen.old, now), old: true),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.items, this.old = false});

  final List<Reminder> items;
  final bool old;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.notifications_none,
                  size: 56, color: Colors.grey.shade400),
              const SizedBox(height: 8),
              Text(t.remindersEmpty,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600)),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final r = items[i];
        final amounts = r.owed.isEmpty
            ? t.customerSettled
            : r.owed
                .map((b) =>
                    '${Money.format(b.amount, exponent: b.exponent)} ${b.currency}')
                .join(' + ');
        return Card(
          child: ListTile(
            title: Text(r.name),
            subtitle: Text('${isoDay(r.day)}  •  $amounts'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (r.owed.isNotEmpty)
                  IconButton(
                    tooltip: t.reminderWhatsapp,
                    icon: const Icon(Icons.chat_outlined),
                    color: AppColors.whatsapp,
                    onPressed: r.phone.isEmpty
                        ? null
                        : () => OpenLink.whatsapp(
                            t.reminderMessage(
                                r.name,
                                context.read<BusinessInfoCubit>().state?.name ??
                                    '',
                                r.owed
                                    .map((b) => Money.show(b.amount,
                                        exponent: b.exponent,
                                        currency: b.currency))
                                    .join(' + ')),
                            phone: r.phone),
                  ),
                // done: the reminder leaves the list and its notification is cancelled
                TextButton(
                  onPressed: () =>
                      context.read<RemindersCubit>().clear(r.contactId),
                  child: Text(t.reminderDone),
                ),
              ],
            ),
            onTap: () => context.push('/customers/${r.contactId}'),
          ),
        );
      },
    );
  }
}
