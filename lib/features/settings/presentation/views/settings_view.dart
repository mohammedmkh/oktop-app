import 'package:oktop_app/features/entries/domain/logic/local_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/features/app_lock/presentation/widgets/app_lock_tile.dart';
import 'package:oktop_app/features/backup/presentation/widgets/backup_tile.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/functions/open_link.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/soft_header.dart';
import 'package:oktop_app/core/widgets/soft_card.dart';
import 'package:oktop_app/features/auth/presentation/cubit/login_state.dart';
import 'package:oktop_app/features/auth/presentation/cubit/logout_cubit.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/reminders/domain/logic/reminder_days.dart';
import 'package:oktop_app/features/reminders/domain/repositories/reminders_repository.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/features/shop/domain/entities/shop_day.dart';
import 'package:oktop_app/features/shop/presentation/cubit/shop_layout_cubit.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_state.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// «المزيد»: the business card, the currencies, the sync, the records and the trash, support on WhatsApp, signing out.
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<LogoutCubit>();
    // null: cancel; false: sign out and keep the notebook; true: sign out and erase it (Z228)
    final erase = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.settingsLogoutTitle),
        content: Text(t.settingsLogoutBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.expense),
              child: Text(t.settingsLogoutErase)),
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.settingsLogout)),
        ],
      ),
    );
    if (erase != null) cubit.logout(erase: erase);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      body: BlocConsumer<LogoutCubit, LoginState>(
        listener: (context, state) {
          if (state is LoginSuccessState) context.go('/login');
          if (state is LoginFailureState) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(t.failureText(state.failure))));
          }
        },
        builder: (context, state) =>
            BlocBuilder<BusinessInfoCubit, BusinessInfo?>(
          builder: (context, info) => ListView(
            padding: EdgeInsets.zero,
            children: [
              SoftHeader(title: t.navMore),
              if (info != null) _BusinessCard(info: info),
              const SizedBox(height: 12),
              // the extended notebook (Z210): what its menu does not show, and the choice of menu
              BlocBuilder<ShopLayoutCubit, ShopLayout?>(
                builder: (context, layout) => layout == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SoftCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              _Item(
                                icon: Icons.account_balance_wallet_outlined,
                                title: t.navCash,
                                onTap: () => context.push('/cashBook'),
                              ),
                              if (layout == ShopLayout.withStock)
                                _Item(
                                  icon: Icons.bar_chart_outlined,
                                  title: t.navReports,
                                  onTap: () => context.push('/reportsPage'),
                                ),
                              _Item(
                                icon: Icons.dashboard_customize_outlined,
                                title: t.shopLayoutTitle,
                                subtitle: layout == ShopLayout.withStock
                                    ? t.shopLayoutWithStock
                                    : t.shopLayoutWithoutStock,
                                onTap: () => _chooseLayout(context, layout),
                                last: true,
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              SoftCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    // the currencies are the operator's (Z211): shown, not chosen here
                    _Item(
                      icon: Icons.currency_exchange,
                      title: t.settingsCurrencies,
                      subtitle: info == null
                          ? null
                          : [
                              for (final c in info.shownCurrencies)
                                Money.symbol(c)
                            ].join('  ·  '),
                      onTap: info == null || info.currencies.length < 2
                          ? null
                          : () => _chooseCurrencies(context, info),
                    ),
                    // a warning on a customer who takes too much on credit in a month; never a refusal
                    _Item(
                      icon: Icons.speed_outlined,
                      title: t.debtLimitTitle,
                      subtitle: info == null
                          ? null
                          : info.monthlyDebtLimit > 0
                              ? Money.show(info.monthlyDebtLimit,
                                  exponent: info.currencyExponent,
                                  currency: info.currency)
                              : t.debtLimitNone,
                      onTap: info == null
                          ? null
                          : () => _editDebtLimit(context, info),
                    ),
                    BlocBuilder<SyncCubit, SyncState>(
                      builder: (context, sync) => _Item(
                        icon: Icons.sync,
                        title: t.moreSync,
                        subtitle: sync.lastSyncAt == null
                            ? t.syncNever
                            : t.syncLastAt(_time(sync.lastSyncAt!)),
                        onTap: () => context.read<SyncCubit>().sync(),
                      ),
                    ),
                    BlocBuilder<SyncCubit, SyncState>(
                      builder: (context, sync) => sync.rejected.isEmpty
                          ? const SizedBox.shrink()
                          : _Item(
                              icon: Icons.error_outline,
                              iconColor: AppColors.expense,
                              iconBackground: AppColors.expenseSoft,
                              title: t.moreRejected(sync.rejected.length),
                              subtitle: t.moreRejectedHint,
                              onTap: () =>
                                  _showRejected(context, sync.rejected),
                            ),
                    ),
                    _Item(
                      icon: Icons.person_off_outlined,
                      title: t.deletedTitle,
                      subtitle: t.deletedHint,
                      onTap: () => context.push('/deleted'),
                    ),
                    _Item(
                      icon: Icons.receipt_long_outlined,
                      title: t.settingsRecords,
                      onTap: () => context.push('/records'),
                    ),
                    AppLockTile(
                      builder: (context, enabled, onTap) => _Item(
                        icon: Icons.fingerprint,
                        title: t.appLockTitle,
                        subtitle: enabled ? t.appLockOn : t.appLockOff,
                        onTap: onTap,
                      ),
                    ),
                    BackupTile(
                      builder: (context, onTap) => _Item(
                        icon: Icons.cloud_upload_outlined,
                        title: t.backupTitle,
                        subtitle: t.backupHint,
                        onTap: onTap,
                      ),
                    ),
                    _Item(
                      icon: Icons.phone_android,
                      title: t.settingsLocalDays,
                      subtitle: info == null
                          ? null
                          : info.localWindowDays >= LocalWindow.everything
                              ? t.settingsLocalAll
                              : t.settingsLocalDaysValue(info.localWindowDays),
                      last: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const _DebtReminders(),
              const SizedBox(height: 12),
              SoftCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    if ((info?.supportWhatsapp ?? '').isNotEmpty)
                      _Item(
                        icon: Icons.chat_outlined,
                        iconColor: AppColors.whatsapp,
                        iconBackground: AppColors.whatsappSoft,
                        title: t.moreSupport,
                        subtitle: t.moreSupportHint,
                        onTap: () => OpenLink.whatsapp(t.moreSupportHello,
                            phone: info!.supportWhatsapp),
                      ),
                    _Item(
                      icon: Icons.logout,
                      iconColor: AppColors.expense,
                      iconBackground: AppColors.expenseSoft,
                      title: t.settingsLogout,
                      titleColor: AppColors.expense,
                      onTap: state is LoginLoadingState
                          ? null
                          : () => _confirmLogout(context),
                      last: true,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text('${t.appName} · ${info?.appVersion ?? ''}',
                    textAlign: TextAlign.center,
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.ink3)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _time(DateTime d) {
    final l = d.toLocal();
    return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
  }
}

/// «تذكير تحصيل الديون»: when in the day the phone reminds, and the customers it will remind about.
class _DebtReminders extends StatefulWidget {
  const _DebtReminders();

  @override
  State<_DebtReminders> createState() => _DebtRemindersState();
}

class _DebtRemindersState extends State<_DebtReminders> {
  final _repo = getIt<RemindersRepository>();
  int? _minute;

  @override
  void initState() {
    super.initState();
    _repo.minuteOfDay().then((m) {
      if (mounted) setState(() => _minute = m);
    });
  }

  TimeOfDay _time(int minute) =>
      TimeOfDay(hour: minute ~/ 60, minute: minute % 60);

  Future<void> _pick() async {
    final picked = await showTimePicker(
        context: context, initialTime: _time(_minute ?? defaultReminderMinute));
    if (picked == null) return;
    final minute = picked.hour * 60 + picked.minute;
    await _repo.setMinuteOfDay(minute);
    if (mounted) setState(() => _minute = minute);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final minute = _minute;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 20, bottom: 6),
          child: Text(t.reminderSettingsTitle,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink2)),
        ),
        SoftCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _Item(
                icon: Icons.alarm_rounded,
                title: t.reminderSettingsTime,
                subtitle: minute == null
                    ? null
                    : t.reminderSettingsTimeHint(_time(minute).format(context)),
                onTap: _pick,
              ),
              _Item(
                icon: Icons.event_note_rounded,
                title: t.reminderSettingsList,
                subtitle: t.reminderSettingsListHint,
                onTap: () => context.push('/reminders'),
                last: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BusinessCard extends StatelessWidget {
  const _BusinessCard({required this.info});

  final BusinessInfo info;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final letter =
        info.name.trim().isEmpty ? 'ز' : info.name.trim().characters.first;
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [AppColors.tintGreen, Color(0xFFF4F9F7)]),
        border: Border.all(color: AppColors.tintGreenEdge),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
            child: Text(letter,
                style: const TextStyle(
                    color: AppColors.brand,
                    fontSize: 22,
                    fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(info.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700)),
                Text(t.settingsBusiness,
                    style:
                        const TextStyle(color: AppColors.ink2, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// «ترتيب الشاشة الرئيسية» of the extended notebook: with the products and stock, or without them.
Future<void> _chooseLayout(BuildContext context, ShopLayout current) async {
  final t = AppLocalizations.of(context)!;
  final cubit = context.read<ShopLayoutCubit>();
  final picked = await showModalBottomSheet<ShopLayout>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
              title: Text(t.shopLayoutTitle,
                  style: const TextStyle(fontWeight: FontWeight.w700))),
          for (final (layout, title, hint) in [
            (
              ShopLayout.withStock,
              t.shopLayoutWithStock,
              t.shopLayoutWithStockHint
            ),
            (
              ShopLayout.withoutStock,
              t.shopLayoutWithoutStock,
              t.shopLayoutWithoutStockHint
            ),
          ])
            ListTile(
              leading: Icon(
                  layout == current
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: AppColors.brand),
              title: Text(title),
              subtitle: Text(hint),
              onTap: () => Navigator.of(context).pop(layout),
            ),
        ],
      ),
    ),
  );
  if (picked != null && picked != current) await cubit.choose(picked);
}

/// Which of the business's currencies (the operator switches them on) the app offers when recording.
Future<void> _chooseCurrencies(BuildContext context, BusinessInfo info) async {
  final t = AppLocalizations.of(context)!;
  final cubit = context.read<BusinessInfoCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final hidden = {...info.hiddenCurrencies};
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.settingsCurrencies,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(t.currenciesChooseHint,
                  style:
                      const TextStyle(fontSize: 12.5, color: AppColors.ink2)),
              for (final c in info.currencies)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${Money.symbol(c)}  $c'),
                  value: c == info.currency || !hidden.contains(c),
                  // the business's own currency is always there
                  onChanged: c == info.currency
                      ? null
                      : (on) => setState(
                          () => on == true ? hidden.remove(c) : hidden.add(c)),
                ),
              const SizedBox(height: 8),
              FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(t.debtLimitSave)),
            ],
          ),
        ),
      ),
    ),
  );
  if (saved != true) return;
  final failure = await cubit.saveHiddenCurrencies(hidden.toList()..sort());
  if (failure != null) {
    messenger.showSnackBar(SnackBar(content: Text(t.failureText(failure))));
  }
}

/// «حدّ الدين خلال الشهر»: one amount for every customer; empty or zero = no limit. Saved on the server, so every phone of
/// the business shows the same.
Future<void> _editDebtLimit(BuildContext context, BusinessInfo info) async {
  final t = AppLocalizations.of(context)!;
  final cubit = context.read<BusinessInfoCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final controller = TextEditingController(
      text: info.monthlyDebtLimit > 0
          ? Money.format(info.monthlyDebtLimit, exponent: info.currencyExponent)
              .replaceAll(',', '')
          : '');
  final minor = await showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(
          18, 16, 18, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.debtLimitTitle,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(t.debtLimitSheetHint,
              style: const TextStyle(fontSize: 12.5, color: AppColors.ink2)),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
                suffixText: Money.symbol(info.currency),
                border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          Text(t.debtLimitNote,
              style: const TextStyle(fontSize: 11.5, color: AppColors.ink3)),
          const SizedBox(height: 12),
          // the theme makes every filled button full width, so it sits alone in the column (not in a row)
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              final v = text.isEmpty
                  ? 0
                  : Money.parse(text, exponent: info.currencyExponent);
              if (v == null || v < 0) {
                messenger
                    .showSnackBar(SnackBar(content: Text(t.debtLimitInvalid)));
                return;
              }
              Navigator.pop(context, v);
            },
            child: Text(t.debtLimitSave),
          ),
          if (info.monthlyDebtLimit > 0)
            Center(
              child: TextButton(
                  onPressed: () => Navigator.pop(context, 0),
                  child: Text(t.debtLimitClear)),
            ),
        ],
      ),
    ),
  );
  controller.dispose();
  if (minor == null || minor == info.monthlyDebtLimit) return;
  final failure = await cubit.saveMonthlyDebtLimit(minor);
  if (failure != null) {
    messenger.showSnackBar(SnackBar(content: Text(t.failureText(failure))));
  }
}

/// What the server refused, with its reason: the facts stay on the phone and are not sent again.
void _showRejected(BuildContext context, List<RejectedFact> facts) {
  final t = AppLocalizations.of(context)!;
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.rejectedTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(t.rejectedBody),
            const SizedBox(height: 8),
            for (final f in facts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(t.rejectReason(f.reason)),
                subtitle: Text([
                  if (f.payload['amount'] is int)
                    '${Money.format(f.payload['amount'] as int, exponent: f.payload['currency'] == 'JOD' ? 3 : 2)} ${f.payload['currency'] ?? ''}',
                  if (f.payload['businessDate'] is String)
                    f.payload['businessDate'] as String,
                ].join(' · ')),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(t.quickDone))
      ],
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.iconColor = AppColors.brand,
    this.iconBackground = AppColors.brandSoft,
    this.titleColor,
    this.last = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Color iconColor;
  final Color iconBackground;
  final Color? titleColor;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: last
              ? null
              : const Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: titleColor)),
                  if (subtitle != null && subtitle!.isNotEmpty)
                    Text(subtitle!,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.ink3)),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_left, color: AppColors.ink3),
          ],
        ),
      ),
    );
  }
}
