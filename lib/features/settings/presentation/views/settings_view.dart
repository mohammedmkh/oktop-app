import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/features/auth/presentation/cubit/login_state.dart';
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
      appBar: AppBar(title: Text(t.navSettings)),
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
