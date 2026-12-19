import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/features/customers/domain/entities/phone_text.dart';
import 'package:oktop_app/features/customers/presentation/widgets/phone_field.dart';
import 'package:oktop_app/core/functions/navigation.dart';
import 'package:oktop_app/core/functions/open_link.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/customers/presentation/widgets/debt_limit_strip.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/round_action.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/reminders/presentation/views/reminder_section.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/personal_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// One customer or trader: the balance big on top, call / WhatsApp reminder / statement, the entries with the balance
/// after each one, and two buttons that stay at the bottom: «أخذ بالدين» and «سدّد» (a trader: «اشتريت منه», «دفعت له»).
class CustomerView extends StatelessWidget {
  const CustomerView({super.key});

  /// The amount screen for this person; [amount] (minor units) fills a full repayment.
  static String newEntryPath(CustomerItem c, String kind,
      {int? amount, String? currency}) {
    final q = Uri(queryParameters: {
      'kind': kind,
      'contact': c.id,
      'name': c.name,
      if (c.phone.isNotEmpty) 'phone': c.phone,
      if (amount != null) 'amount': '$amount',
      if (currency != null) 'currency': currency,
      if (c.isTrader) 'trader': '1',
      // this month's debts and the limit, for the warning on the amount screen
      if (!c.isTrader && c.monthLimit > 0) ...{
        'monthTaken': '${c.monthTaken}',
        'monthLimit': '${c.monthLimit}',
      },
      // every currency's balance: the amount screen shows the one of the currency picked there
      if (c.balances.isNotEmpty)
        'balances':
            [for (final b in c.balances) '${b.currency}:${b.amount}'].join(','),
    }).query;
    return '/entries/new?$q';
  }

  /// The WhatsApp text: what the customer owes, per currency, from this business.
  static String _reminder(AppLocalizations t, CustomerItem c, String business) {
    final amounts = [
      for (final b in c.owed)
        Money.show(b.amount, exponent: b.exponent, currency: b.currency)
    ].join(' + ');
    return t.reminderMessage(c.name, business, amounts);
  }

  /// A plain-text statement of the entries on the phone, to send on WhatsApp.
  static String _statement(AppLocalizations t, CustomerItem c,
      List<EntryItem> entries, String business) {
    final lines = <String>[
      '${t.statementTitle} · ${c.name}',
      if (business.isNotEmpty) business,
      '',
      for (final e in entries.where((e) => !e.refused).take(40))
        '${e.businessDate}  ${_kindWord(t, e.entryKind, c.isTrader)}  ${Money.show(e.amount, exponent: e.exponent, currency: e.currency)}${e.note.isEmpty ? '' : '  (${e.note})'}',
      '',
      for (final b in c.balances)
        '${c.isTrader ? t.traderOwedLabel : t.customerBalance}: ${Money.show(b.amount, exponent: b.exponent, currency: b.currency)}',
    ];
    return lines.join('\n');
  }

  static String _kindWord(AppLocalizations t, String kind, bool trader) =>
      switch (kind) {
        'debt' => trader ? t.traderBought : t.customerTook,
        'repayment' => trader ? t.traderPaid : t.customerPaid,
        'expense' => t.entryKindExpense,
        _ => t.entryKindIncome,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<CustomerCubit, CustomerState>(
      builder: (context, state) {
        final c = state.customer;
        if (!state.loaded) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (c == null) {
          return Scaffold(
              appBar: AppBar(), body: Center(child: Text(t.customersEmpty)));
        }
        final business = context.watch<BusinessInfoCubit>().state?.name ?? '';
        final entries = state.entries ?? const <EntryItem>[];
        final debtColor = c.isTrader ? AppColors.payable : AppColors.expense;
        return Scaffold(
          backgroundColor: AppColors.paper,
          body: Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          _Header(person: c),
                          _BalanceCard(
                            person: c,
                            entries: entries,
                            onRemind: c.owed.isEmpty || c.phone.isEmpty
                                ? null
                                : () => OpenLink.whatsapp(
                                    _reminder(t, c, business),
                                    phone: c.phone),
                            onStatement: () => customNavigate(
                                context, '/customers/${c.id}/statement',
                                extra: (
                                  person: c,
                                  text: _statement(t, c, entries, business)
                                )),
                          ),
                        ],
                      ),
                    ),
                    if (c.limitUsed != null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                          child: DebtLimitStrip(person: c),
                        ),
                      ),
                    if (!c.isTrader && c.standing == CustomerStanding.owes)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                          child: ReminderSection(contactId: c.id),
                        ),
                      ),
                    // a full repayment per currency
                    if (c.owed.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              for (final b in c.owed)
                                ActionChip(
                                  avatar: const Icon(Icons.done_all,
                                      size: 18, color: AppColors.income),
                                  label: Text(
                                      '${c.isTrader ? t.traderPayAll : t.customerPayAll} ${Money.show(b.amount, exponent: b.exponent, currency: b.currency)}'),
                                  onPressed: () => context.push(newEntryPath(
                                      c, 'repayment',
                                      amount: b.amount, currency: b.currency)),
                                ),
                            ],
                          ),
                        ),
                      ),
                    SliverToBoxAdapter(
                      child: _Timeline(person: c, entries: entries),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
                        child: state.hasAll
                            ? const SizedBox.shrink()
                            : _Older(state: state, person: c),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                    16, 10, 16, 16 + MediaQuery.paddingOf(context).bottom),
                child: Row(
                  children: [
                    Expanded(
                      child: _DuoButton(
                        color: debtColor,
                        icon: Icons.arrow_upward_rounded,
                        label: c.isTrader
                            ? t.traderBought
                            : (context.watch<PersonalCubit>().state
                                ? t.personTookP
                                : t.customerTook),
                        onTap: () => context.push(newEntryPath(c, 'debt')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DuoButton(
                        color: AppColors.deep,
                        icon: Icons.arrow_downward_rounded,
                        label: c.isTrader
                            ? t.traderPaid
                            : (context.watch<PersonalCubit>().state
                                ? t.personPaidP
                                : t.customerPaid),
                        onTap: () => context.push(newEntryPath(c, 'repayment')),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.person});

  final CustomerItem person;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      padding:
          EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top + 6, 8, 12),
      child: Row(
        children: [
          const SizedBox(width: 8),
          _RoundButton(
            icon: Icons.arrow_back_rounded,
            onTap: () => context.pop(),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(person.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700)),
                Text(
                    person.phone.isNotEmpty
                        ? person.phone
                        : (context.watch<PersonalCubit>().state
                            ? t.kindPersonP
                            : (person.isTrader
                                ? t.kindTrader
                                : t.kindCustomer)),
                    textDirection:
                        person.phone.isNotEmpty ? TextDirection.ltr : null,
                    style:
                        const TextStyle(color: AppColors.ink3, fontSize: 12.5)),
              ],
            ),
          ),
          _RoundButton(
            tooltip: t.personEdit,
            icon: Icons.edit_outlined,
            onTap: () => _editPerson(context, person),
          ),
          const SizedBox(width: 8),
          _RoundButton(
            tooltip: t.personDelete,
            icon: Icons.delete_outline,
            onTap: () => _confirmDelete(context, person),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

/// A new name or phone (Z230). The same name or number as another person is said before saving, never refused.
Future<void> _editPerson(BuildContext context, CustomerItem person) async {
  final t = AppLocalizations.of(context)!;
  final cubit = context.read<CustomerCubit>();
  final sync = context.read<SyncCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final name = TextEditingController(text: person.name);
  var phone = person.phone;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.personEditTitle,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          TextField(
            controller: name,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
                labelText:
                    person.isTrader ? t.addTraderName : t.addCustomerName),
          ),
          const SizedBox(height: 10),
          PhoneField(
            value: phone,
            label: t.addCustomerPhone,
            onChanged: (v) => phone = v,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              if (name.text.trim().isEmpty) return;
              final same =
                  await cubit.lookalikes(name: name.text, phone: phone);
              if (!ctx.mounted) return;
              final oddNumber = phone != person.phone && oddPhoneLength(phone);
              if (same.sameName.isNotEmpty ||
                  same.samePhone.isNotEmpty ||
                  oddNumber) {
                final go = await showDialog<bool>(
                  context: ctx,
                  builder: (d) => AlertDialog(
                    content: Text([
                      if (oddNumber) t.personPhoneLength,
                      if (same.sameName.isNotEmpty)
                        t.personSameName(same.sameName.join('، ')),
                      if (same.samePhone.isNotEmpty)
                        t.personSamePhone(same.samePhone.join('، ')),
                    ].join('\n\n')),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.of(d).pop(false),
                          child: Text(t.cancel)),
                      TextButton(
                          onPressed: () => Navigator.of(d).pop(true),
                          child: Text(t.personSaveAnyway)),
                    ],
                  ),
                );
                if (go != true || !ctx.mounted) return;
              }
              Navigator.of(ctx).pop(true);
            },
            child: Text(t.entrySave),
          ),
        ],
      ),
    ),
  );
  final newName = name.text;
  name.dispose();
  if (saved != true) return;
  final failure = await cubit.edit(name: newName, phone: phone);
  if (failure != null) {
    messenger.showSnackBar(SnackBar(content: Text(t.failureText(failure))));
    return;
  }
  sync.syncSoon();
}

/// Asks first; a person who still owes (or is owed) gets the amount in the question. Soft: the server keeps everything.
Future<void> _confirmDelete(BuildContext context, CustomerItem person) async {
  final t = AppLocalizations.of(context)!;
  final cubit = context.read<CustomerCubit>();
  final sync = context.read<SyncCubit>();
  final messenger = ScaffoldMessenger.of(context);
  // nothing to keep for someone with no entries, so nothing is said about it
  final hasHistory = (cubit.state.entries?.isNotEmpty ?? false) ||
      person.balances.isNotEmpty ||
      person.lastEntryAt != null;
  // what deleting writes off: a loss when they owe, a gain when the business owes them (Z236)
  String sum({required bool loss}) => [
        for (final b in person.balances)
          if (b.amount != 0 && ((b.amount > 0) != person.isTrader) == loss)
            Money.show(b.amount.abs(),
                exponent: b.exponent, currency: b.currency)
      ].join(' + ');
  final lost = sum(loss: true);
  final gained = sum(loss: false);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(t.personDeleteTitle(person.name)),
      content: hasHistory
          ? Text([
              if (lost.isNotEmpty) t.personDeleteLoss(lost),
              if (gained.isNotEmpty) t.personDeleteGain(gained),
              t.personDeleteBody,
            ].join('\n\n'))
          : null,
      actions: [
        TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.cancel)),
        TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.expense),
            child: Text(t.personDelete)),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  final failure = await cubit.delete();
  if (!context.mounted) return;
  if (failure != null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t.failureText(failure))));
    return;
  }
  sync.syncSoon();
  // the undo stays for six seconds, on the list the page returns to
  messenger.showSnackBar(SnackBar(
    content: Text(t.personDeleted(person.name)),
    duration: const Duration(seconds: 6),
    persist: false,
    action: SnackBarAction(
      label: t.entryUndo,
      onPressed: () async {
        await cubit.restore();
        sync.syncSoon();
      },
    ),
  ));
  context.pop();
}

/// The dark card in the middle: the balance in gold, how long he has been in the book, his moves and his last
/// repayment; under it the four square shortcuts.
class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.person,
    required this.entries,
    required this.onRemind,
    required this.onStatement,
  });

  final CustomerItem person;
  final List<EntryItem> entries;
  final VoidCallback? onRemind;
  final VoidCallback onStatement;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final personal = context.watch<PersonalCubit>().state;
    final owes = person.standing == CustomerStanding.owes;
    final settled = person.standing == CustomerStanding.settled;
    final trader = person.isTrader;
    String show(CurrencyAmount b) =>
        Money.show(b.amount.abs(), exponent: b.exponent, currency: b.currency);
    // the newest repayment on the phone
    final paid = entries
        .where((e) => !e.refused && e.entryKind == 'repayment')
        .map((e) => DateTime.tryParse(e.businessDate))
        .whereType<DateTime>()
        .fold<DateTime?>(null, (a, d) => a == null || d.isAfter(a) ? d : a);
    final now = DateTime.now();
    final paidDays = paid == null
        ? null
        : DateTime(now.year, now.month, now.day).difference(paid).inDays;
    final meta = [
      if (!personal) trader ? t.kindTrader : t.kindCustomer,
      t.movesCount(entries.length),
      if (paidDays != null)
        paidDays <= 0 ? t.lastRepaymentToday : t.lastRepaymentAgo(paidDays),
    ].join(' · ');
    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: trader && owes
                    ? const [AppColors.heroOweStart, AppColors.heroOweEnd]
                    : const [AppColors.heroStart, AppColors.heroEnd]),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                  color: AppColors.heroEnd.withValues(alpha: .24),
                  blurRadius: 24,
                  offset: const Offset(0, 12)),
            ],
          ),
          child: Column(
            children: [
              Text(
                  personal
                      ? t.personBalanceTitleP
                      : owes
                          ? (trader
                              ? t.traderBalanceTitle
                              : t.customerBalanceTitle)
                          : settled
                              ? t.balanceAfter
                              : t.personInCredit,
                  style: const TextStyle(fontSize: 13, color: Colors.white70)),
              if (settled || person.balances.isEmpty)
                Text(t.customerSettled,
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                        color: AppColors.gold))
              else ...[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(show(person.balances.first),
                      style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                          color: AppColors.gold)),
                ),
                for (final b in person.balances.skip(1))
                  Text(show(b),
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.gold)),
              ],
              const SizedBox(height: 2),
              Text(meta,
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(fontSize: 11.5, color: Colors.white60)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              RoundAction(
                icon: Icons.call_outlined,
                label: t.actionCall,
                color: AppColors.deep,
                background: AppColors.paperCard,
                onTap: person.phone.isEmpty
                    ? null
                    : () => OpenLink.call(person.phone),
              ),
              RoundAction(
                icon: Icons.chat_outlined,
                label: t.actionRemindShort,
                color: AppColors.deep,
                background: AppColors.paperCard,
                onTap: onRemind,
              ),
              RoundAction(
                icon: Icons.description_outlined,
                label: t.statementTitle,
                color: AppColors.deep,
                background: AppColors.paperCard,
                onTap: onStatement,
              ),
              RoundAction(
                icon: Icons.history_rounded,
                label: t.settingsRecords,
                color: AppColors.deep,
                background: AppColors.paperCard,
                onTap: () => context.push('/records'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A round button of the paper look (back, edit, delete).
class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap, this.tooltip});

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: AppColors.paperCard,
      shape: const CircleBorder(side: BorderSide(color: AppColors.paperLine)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, size: 19, color: AppColors.ink2)),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}

/// One of the two buttons fixed at the bottom.
class _DuoButton extends StatelessWidget {
  const _DuoButton(
      {required this.color,
      required this.icon,
      required this.label,
      required this.onTap});

  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: color,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: Colors.white),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      );
}

/// The entries grouped by day, newest first, each with the balance right after it (worked back from today's balance).
class _Timeline extends StatelessWidget {
  const _Timeline({required this.person, required this.entries});

  final CustomerItem person;
  final List<EntryItem> entries;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    // nothing on the phone and nothing owed; with a balance, the carried line below says where it stands
    if (entries.isEmpty && person.balances.every((b) => b.amount == 0)) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Text(t.personNoEntries,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.ink2)),
      );
    }
    final running = <String, int>{
      for (final b in person.balances) b.currency: b.amount
    };
    final children = <Widget>[];
    var group = <Widget>[];
    void closeDay() {
      if (group.isEmpty) return;
      children.add(Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
            color: AppColors.paperCard,
            border: Border.all(color: AppColors.paperLine),
            borderRadius: BorderRadius.circular(18)),
        child: Column(children: [
          for (var i = 0; i < group.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.paperLine),
            group[i],
          ],
        ]),
      ));
      group = [];
    }

    String? day;
    for (final e in entries) {
      final after = running[e.currency] ?? 0;
      final delta = e.refused
          ? 0
          : e.entryKind == 'debt'
              ? e.amount
              : e.entryKind == 'repayment'
                  ? -e.amount
                  : 0;
      running[e.currency] = after - delta;
      if (e.businessDate != day) {
        closeDay();
        day = e.businessDate;
        children.add(Padding(
          padding: const EdgeInsets.fromLTRB(6, 12, 6, 5),
          child: Text(_dayTitle(t, e.businessDate),
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink3)),
        ));
      }
      group.add(_MoveTile(entry: e, trader: person.isTrader, after: after));
    }
    closeDay();
    // what is left after walking back is what he owed before the oldest entry shown: one line per currency
    for (final b in person.balances) {
      final before = running[b.currency] ?? 0;
      if (before == 0) continue;
      children.add(Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
              color: AppColors.paperField,
              borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              Expanded(
                child: Text(
                    day == null ? t.balanceBeforeAll : t.balanceBefore(day),
                    style: const TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w600)),
              ),
              Text(
                  Money.show(before,
                      exponent: b.exponent, currency: b.currency),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  static String _dayTitle(AppLocalizations t, String date) {
    final now = DateTime.now();
    String iso(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    if (date == iso(now)) return t.quickToday;
    if (date == iso(now.subtract(const Duration(days: 1)))) return t.yesterday;
    return date;
  }
}

class _MoveTile extends StatelessWidget {
  const _MoveTile(
      {required this.entry, required this.trader, required this.after});

  final EntryItem entry;
  final bool trader;
  final int after;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final debt = entry.entryKind == 'debt';
    // what raises the balance is red (amber for a trader), what lowers it green
    final color = debt
        ? (trader ? AppColors.payable : AppColors.expense)
        : AppColors.income;
    final time = DateTime.tryParse(entry.recordedAt)?.toLocal();
    final sub = [
      if (time != null)
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      if (entry.note.isNotEmpty) entry.note,
      '${t.balanceAfter} ${Money.format(after, exponent: entry.exponent)}',
    ].join(' · ');
    return InkWell(
      onTap: () => context.push('/entries/${entry.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(
                  debt
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  color: color,
                  size: 17),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(CustomerView._kindWord(t, entry.entryKind, trader),
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                  if (entry.refused)
                    Text(t.entryRefused,
                        style: const TextStyle(
                            fontSize: 11.5, color: AppColors.expense)),
                  Text(sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.ink3)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
                Money.show(entry.amount,
                    exponent: entry.exponent, currency: entry.currency),
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: debt ? AppColors.ink : AppColors.income)),
          ],
        ),
      ),
    );
  }
}

/// The entries older than the phone keeps, read from the server on request.
class _Older extends StatelessWidget {
  const _Older({required this.state, required this.person});

  final CustomerState state;
  final CustomerItem person;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<CustomerCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.older == null)
          TextButton.icon(
            onPressed: state.olderLoading ? null : cubit.loadOlder,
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
              style: const TextStyle(fontWeight: FontWeight.w600)),
          for (final e in state.older!)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                  '${CustomerView._kindWord(t, e.entryKind, person.isTrader)}  ${Money.show(e.amount, exponent: e.exponent, currency: e.currency)}'),
              subtitle: Text(e.businessDate),
            ),
          if (state.olderHasMore)
            TextButton(
              onPressed: state.olderLoading ? null : cubit.loadOlder,
              child: Text(t.customerOlder),
            ),
        ],
        if (state.olderFailureCode != null)
          Text(t.failureText(Failure(code: state.olderFailureCode!)),
              style: const TextStyle(color: AppColors.expense)),
      ],
    );
  }
}
