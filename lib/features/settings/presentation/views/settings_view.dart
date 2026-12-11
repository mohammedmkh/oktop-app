import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/functions/open_link.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/brand_header.dart';
import 'package:oktop_app/core/widgets/soft_card.dart';
import 'package:oktop_app/features/auth/presentation/cubit/login_state.dart';
import 'package:oktop_app/features/auth/presentation/cubit/logout_cubit.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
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
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.settingsLogoutTitle),
        content: Text(t.settingsLogoutBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.settingsLogout)),
        ],
      ),
    );
    if (yes == true) cubit.logout();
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
              BrandHeader(title: t.navMore),
              if (info != null) _BusinessCard(info: info),
              const SizedBox(height: 12),
              SoftCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _Item(
                      icon: Icons.currency_exchange,
                      title: t.settingsCurrencies,
                      subtitle: info?.currency,
                      onTap: () async {
                        final cubit = context.read<BusinessInfoCubit>();
                        await context.push('/currencies');
                        cubit.load(); // the default may have changed
                      },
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
                              onTap: () => _showRejected(context, sync.rejected),
                            ),
                    ),
                    _Item(
                      icon: Icons.notifications_none_rounded,
                      title: t.remindersTitle,
                      onTap: () => context.push('/reminders'),
                    ),
                    _Item(
                      icon: Icons.receipt_long_outlined,
                      title: t.settingsRecords,
                      onTap: () => context.push('/records'),
                    ),
                    _Item(
                      icon: Icons.delete_outline,
                      title: t.settingsTrash,
                      onTap: () => context.push('/trash'),
                    ),
                    _Item(
                      icon: Icons.phone_android,
                      title: t.settingsLocalDays,
                      subtitle: info == null
                          ? null
                          : t.settingsLocalDaysValue(info.localWindowDays),
                      last: true,
                    ),
                  ],
                ),
              ),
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
        gradient:
            const LinearGradient(colors: [AppColors.brand, Color(0xFF0E8A64)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: const Color(0x2EFFFFFF),
                borderRadius: BorderRadius.circular(16)),
            child: Text(letter,
                style: const TextStyle(
                    color: Colors.white,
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
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700)),
                Text(t.settingsBusiness,
                    style: const TextStyle(
                        color: Color(0xD9FFFFFF), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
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
                  if (f.payload['businessDate'] is String) f.payload['businessDate'] as String,
                ].join(' · ')),
              ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t.quickDone))],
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
