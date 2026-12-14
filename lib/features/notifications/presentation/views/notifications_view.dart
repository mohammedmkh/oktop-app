import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/functions/navigation.dart';
import 'package:oktop_app/core/functions/open_link.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/notifications/domain/entities/app_notice.dart';
import 'package:oktop_app/features/notifications/domain/logic/notice_time.dart';
import 'package:oktop_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// «الإشعارات»: today's and the older ones; a tap opens what the notice is about.
class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<NotificationsCubit, List<AppNotice>?>(
      builder: (context, notices) {
        final now = DateTime.now();
        final today = [
          for (final n in notices ?? const <AppNotice>[])
            if (isSameDay(n.at, now)) n
        ];
        final older = [
          for (final n in notices ?? const <AppNotice>[])
            if (!isSameDay(n.at, now)) n
        ];
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.brand,
            foregroundColor: Colors.white,
            title: Text(t.noticesTitle,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            actions: [
              if ((notices ?? const []).any((n) => !n.read))
                TextButton(
                  onPressed: () =>
                      context.read<NotificationsCubit>().markRead(),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: Text(t.noticesReadAll),
                ),
              if ((notices ?? const []).isNotEmpty)
                IconButton(
                  tooltip: t.noticesClearAll,
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: () => context.read<NotificationsCubit>().clear(),
                ),
            ],
          ),
          body: notices == null
              ? const Center(child: CircularProgressIndicator())
              : notices.isEmpty
                  ? const _Empty()
                  : ListView(
                      padding: const EdgeInsets.all(14),
                      children: [
                        if (today.isNotEmpty) _Section(t.noticesToday),
                        for (final n in today) _NoticeCard(notice: n),
                        if (older.isNotEmpty) _Section(t.noticesOlder),
                        for (final n in older) _NoticeCard(notice: n),
                      ],
                    ),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
        child: Text(text,
            style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.ink2)),
      );
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.notifications_none_rounded,
                size: 56, color: AppColors.brand),
            const SizedBox(height: 12),
            Text(t.noticesEmpty,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(t.noticesEmptyHint,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.ink2)),
          ],
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.notice});

  final AppNotice notice;

  /// The subscription notices that ask for a renewal.
  bool get _wantsRenewal =>
      notice.isSubscription && notice.kind != NoticeKind.subRenewed;

  void _open(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    context.read<NotificationsCubit>().markRead(notice.id);
    if (notice.kind == NoticeKind.collect) {
      customNavigate(context, '/customers/${notice.data['contactId']}');
    } else if (_wantsRenewal) {
      final phone =
          context.read<BusinessInfoCubit>().state?.supportWhatsapp ?? '';
      if (phone.isNotEmpty) {
        OpenLink.whatsapp(t.moreSupportHello, phone: phone);
      }
    } else if (notice.kind == NoticeKind.rejected) {
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t.noticeRejected),
          content: Text(t.rejectReason(notice.data['reason'] ?? '')),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(t.quickDone)),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final dates = MaterialLocalizations.of(context);
    final data = notice.data;
    final (icon, soft, color, title, body) = switch (notice.kind) {
      NoticeKind.collect => (
          Icons.event_note_rounded,
          AppColors.payableSoft,
          AppColors.payable,
          t.noticeCollect(data['name'] ?? ''),
          t.noticeCollectBody(data['amount'] ?? ''),
        ),
      NoticeKind.subSoon => (
          Icons.schedule,
          AppColors.accentSoft,
          AppColors.payable,
          t.noticeSoon(int.tryParse(data['days'] ?? '') ?? 0),
          t.noticeRenewHint,
        ),
      NoticeKind.subToday => (
          Icons.schedule,
          AppColors.accentSoft,
          AppColors.payable,
          t.subscriptionTodayBody,
          t.noticeRenewHint,
        ),
      NoticeKind.subGrace => (
          Icons.lock_clock_outlined,
          AppColors.expenseSoft,
          AppColors.expense,
          t.subscriptionGrace(dates.formatMediumDate(
              DateTime.tryParse(data['until'] ?? '') ?? notice.at)),
          t.noticeRenewHint,
        ),
      NoticeKind.subStopped => (
          Icons.lock_outline,
          AppColors.expenseSoft,
          AppColors.expense,
          t.noticeStopped,
          t.subscriptionStoppedBody,
        ),
      NoticeKind.subRenewed => (
          Icons.check_circle_outline,
          AppColors.incomeSoft,
          AppColors.income,
          t.noticeRenewed,
          t.subscriptionRenewedBody,
        ),
      NoticeKind.rejected => (
          Icons.error_outline,
          AppColors.payableSoft,
          AppColors.payable,
          t.noticeRejected,
          [data['amount'], data['date'], t.noticeRejectedHint]
              .nonNulls
              .join(' · '),
        ),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
          color: AppColors.card, borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: Container(
          decoration: notice.read
              ? null
              : const BoxDecoration(
                  border: BorderDirectional(
                      start: BorderSide(color: AppColors.brand, width: 4))),
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                    color: soft, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: notice.read
                                ? FontWeight.w500
                                : FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(body,
                        style: const TextStyle(
                            fontSize: 12.5, color: AppColors.ink2)),
                    if (_wantsRenewal)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(t.noticeContact,
                            style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.brand,
                                decoration: TextDecoration.underline)),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(noticeTime(notice.at, DateTime.now()),
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontSize: 11, color: AppColors.ink3)),
            ],
          ),
        ),
      ),
    );
  }
}
