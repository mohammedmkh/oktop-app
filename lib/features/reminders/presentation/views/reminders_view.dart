import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/functions/open_link.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/person_avatar.dart';
import 'package:oktop_app/features/reminders/domain/entities/reminder.dart';
import 'package:oktop_app/features/reminders/domain/logic/reminder_days.dart';
import 'package:oktop_app/features/reminders/presentation/cubit/reminders_cubit.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Debt collection: the customers to remind, in three tabs (soon, today, old). Local to the phone. The paper look: a
/// round back, the dark card with what is due today and before, then a card per customer with WhatsApp, call and done.
class RemindersView extends StatelessWidget {
  const RemindersView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: 1,
      child: Scaffold(
        backgroundColor: AppColors.paper,
        body: SafeArea(
          child: BlocBuilder<RemindersCubit, RemindersState>(
            builder: (context, state) {
              if (state.reminders == null) {
                return const Center(child: CircularProgressIndicator());
              }
              final now = context.read<RemindersCubit>().clock();
              final soon = state.of(ReminderWhen.soon, now);
              final today = state.of(ReminderWhen.today, now);
              final old = state.of(ReminderWhen.old, now);
              final due = [...today, ...old];
              return Column(
                children: [
                  _Top(waiting: due.length),
                  if (due.any((r) => r.owed.isNotEmpty)) _DueCard(due: due),
                  const _Tabs(),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _List(items: soon),
                        _List(items: today),
                        _List(items: old, old: true),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Top extends StatelessWidget {
  const _Top({required this.waiting});

  final int waiting;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Material(
            color: AppColors.paperCard,
            shape: const CircleBorder(
                side: BorderSide(color: AppColors.paperLine)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => context.pop(),
              child: const SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(Icons.arrow_back_rounded,
                      size: 19, color: AppColors.ink2)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.remindersTitle,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700)),
                if (waiting > 0)
                  Text(t.remindersWaiting(waiting),
                      style:
                          const TextStyle(fontSize: 12, color: AppColors.ink3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What the customers to remind today (and the late ones) owe, per currency, in red on the dark card.
class _DueCard extends StatelessWidget {
  const _DueCard({required this.due});

  final List<Reminder> due;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final totals = <String, (int, int)>{};
    for (final r in due) {
      for (final b in r.owed) {
        final (sum, _) = totals[b.currency] ?? (0, b.exponent);
        totals[b.currency] = (sum + b.amount, b.exponent);
      }
    }
    final lines = [
      for (final e in totals.entries)
        Money.show(e.value.$1,
            exponent: e.value.$2, currency: e.key, whole: true)
    ];
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.fromLTRB(18, 13, 18, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [AppColors.heroStart, AppColors.heroEnd]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: AppColors.heroEnd.withValues(alpha: .24),
              blurRadius: 24,
              offset: const Offset(0, 12)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.remindersDueTotal,
              style: const TextStyle(fontSize: 13, color: Colors.white70)),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(lines.first,
                style: const TextStyle(
                    fontSize: 36,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onHeroLate)),
          ),
          for (final l in lines.skip(1))
            Text(l,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onHeroLate)),
        ],
      ),
    );
  }
}

/// Soon | today | old as one segmented control.
class _Tabs extends StatelessWidget {
  const _Tabs();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
          color: AppColors.paperField, borderRadius: BorderRadius.circular(14)),
      child: TabBar(
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
            color: AppColors.paperCard,
            borderRadius: BorderRadius.circular(11)),
        labelColor: AppColors.heroEnd,
        unselectedLabelColor: AppColors.ink3,
        labelStyle:
            const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
        unselectedLabelStyle:
            const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
        tabs: [
          Tab(height: 34, text: t.remindersSoon),
          Tab(height: 34, text: t.remindersToday),
          Tab(height: 34, text: t.remindersOld),
        ],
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
              const Icon(Icons.notifications_none,
                  size: 52, color: AppColors.ink3),
              const SizedBox(height: 8),
              Text(t.remindersEmpty,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.ink2)),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) => _Card(reminder: items[i], old: old),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.reminder, required this.old});

  final Reminder reminder;
  final bool old;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final r = reminder;
    final amounts = r.owed
        .map((b) => Money.show(b.amount,
            exponent: b.exponent, currency: b.currency, whole: true))
        .join(' + ');
    return Material(
      color: AppColors.paperCard,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.paperLine)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/customers/${r.contactId}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  PersonAvatar(name: r.name, size: 40, solid: true),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 14.5, fontWeight: FontWeight.w600)),
                        // the reminder's day: a red chip once it has passed
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 1),
                          decoration: BoxDecoration(
                              color: old
                                  ? AppColors.expense
                                  : AppColors.paperField,
                              borderRadius: BorderRadius.circular(10)),
                          child: Text(isoDay(r.day),
                              style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: old ? Colors.white : AppColors.ink2)),
                        ),
                      ],
                    ),
                  ),
                  Text(r.owed.isEmpty ? t.customerSettled : amounts,
                      style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color:
                              r.owed.isEmpty ? AppColors.ink3 : AppColors.ink)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (r.owed.isNotEmpty) ...[
                    Expanded(
                      flex: 3,
                      child: _Pill(
                        icon: Icons.chat_outlined,
                        label: t.reminderWhatsappShort,
                        filled: true,
                        onTap: r.phone.isEmpty
                            ? null
                            : () => OpenLink.whatsapp(
                                t.reminderMessage(
                                    r.name,
                                    context
                                            .read<BusinessInfoCubit>()
                                            .state
                                            ?.name ??
                                        '',
                                    r.owed
                                        .map((b) => Money.show(b.amount,
                                            exponent: b.exponent,
                                            currency: b.currency))
                                        .join(' + ')),
                                phone: r.phone),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    flex: 2,
                    child: _Pill(
                      icon: Icons.call_outlined,
                      label: t.actionCall,
                      onTap:
                          r.phone.isEmpty ? null : () => OpenLink.call(r.phone),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // done: the reminder leaves the list and its notification is cancelled
                  Expanded(
                    flex: 2,
                    child: _Pill(
                      icon: Icons.check_rounded,
                      label: t.reminderDone,
                      onTap: () =>
                          context.read<RemindersCubit>().clear(r.contactId),
                    ),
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

/// A button of the card: filled deep green, or a light one with an edge.
class _Pill extends StatelessWidget {
  const _Pill(
      {required this.icon,
      required this.label,
      required this.onTap,
      this.filled = false});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    final fg = filled ? Colors.white : (off ? AppColors.ink3 : AppColors.ink);
    return Material(
      color: filled
          ? (off ? AppColors.deep.withValues(alpha: .4) : AppColors.deep)
          : AppColors.paperCard,
      shape: StadiumBorder(
          side: BorderSide(
              color: filled ? Colors.transparent : AppColors.paperLine)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 38,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 5),
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: fg)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
