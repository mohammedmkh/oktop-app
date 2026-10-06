import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/features/auth/presentation/cubit/login_state.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/features/auth/presentation/cubit/logout_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The settings tab. Only signing out for now; the rest of the settings arrive with their own tasks.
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
      appBar: AppBar(title: Text(t.navMore)),
      body: BlocConsumer<LogoutCubit, LoginState>(
        listener: (context, state) {
          if (state is LoginSuccessState) context.go('/login');
          if (state is LoginFailureState) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(t.failureText(state.failure))));
          }
        },
        builder: (context, state) => ListView(
          children: [
            BlocBuilder<BusinessInfoCubit, BusinessInfo?>(
              builder: (context, info) {
                if (info == null) return const SizedBox.shrink();
                return Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.storefront_outlined),
                      title: Text(t.settingsBusiness),
                      subtitle: Text(info.name),
                    ),
                    ListTile(
                      leading: const Icon(Icons.currency_exchange),
                      title: Text(t.settingsCurrencies),
                      subtitle: Text(info.currency),
                      trailing: const Icon(Icons.chevron_left),
                      onTap: () async {
                        final info = context.read<BusinessInfoCubit>();
                        await context.push('/currencies');
                        // the default may have changed: show the new one
                        info.load();
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.phone_android),
                      title: Text(t.settingsLocalDays),
                      subtitle:
                          Text(t.settingsLocalDaysValue(info.localWindowDays)),
                    ),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: Text(t.settingsAppVersion),
                      subtitle: Text(info.appVersion),
                    ),
                    const Divider(),
                  ],
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: Text(t.cashShortcutRecords),
              onTap: () => context.push('/records'),
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet_outlined),
              title: Text(t.settingsChannels),
              onTap: () => context.push('/channels'),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(t.settingsLogout),
              enabled: state is! LoginLoadingState,
              onTap: () => _confirmLogout(context),
            ),
          ],
        ),
      ),
    );
  }
}
