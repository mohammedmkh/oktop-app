import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/functions/navigation.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/notifications/domain/entities/app_notice.dart';
import 'package:oktop_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The bell on a green header, with how many notices are not read.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key, this.color = Colors.white});

  /// White on the green header, grey on a light one.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => getIt<NotificationsCubit>(),
      child: BlocBuilder<NotificationsCubit, List<AppNotice>?>(
        builder: (context, notices) {
          final unread = (notices ?? const []).where((n) => !n.read).length;
          return IconButton(
            tooltip: t.noticesTitle,
            color: color,
            onPressed: () => customNavigate(context, '/notifications'),
            icon: Badge(
              isLabelVisible: unread > 0,
              backgroundColor: AppColors.expense,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_rounded),
            ),
          );
        },
      ),
    );
  }
}
