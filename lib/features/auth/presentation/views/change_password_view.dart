import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/features/auth/presentation/cubit/change_password_cubit.dart';
import 'package:oktop_app/features/auth/presentation/cubit/login_state.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The first screen after signing in with a password the operator made: nothing else opens until it is changed.
class ChangePasswordView extends StatefulWidget {
  const ChangePasswordView({super.key});

  @override
  State<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<ChangePasswordView> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _again = TextEditingController();
  var _hide = true;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _again.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    context
        .read<ChangePasswordCubit>()
        .change(current: _current.text, next: _next.text);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    InputDecoration field(String label) => InputDecoration(
          labelText: label,
          suffixIcon: IconButton(
            icon: Icon(_hide
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined),
            onPressed: () => setState(() => _hide = !_hide),
          ),
        );
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<ChangePasswordCubit, LoginState>(
          listener: (context, state) {
            if (state is LoginSuccessState) context.go('/');
          },
          builder: (context, state) {
            final loading = state is LoginLoadingState;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: _form,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(t.changePasswordTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Text(t.changePasswordHint,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge),
                        const SizedBox(height: 28),
                        TextFormField(
                          controller: _current,
                          enabled: !loading,
                          obscureText: _hide,
                          textDirection: TextDirection.ltr,
                          decoration: field(t.changePasswordCurrent),
                          validator: (v) => (v == null || v.isEmpty)
                              ? t.loginFieldRequired
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _next,
                          enabled: !loading,
                          obscureText: _hide,
                          textDirection: TextDirection.ltr,
                          decoration: field(t.changePasswordNew),
                          validator: (v) {
                            if (v == null || v.length < 8)
                              return t.changePasswordTooShort;
                            if (v == _current.text) return t.changePasswordSame;
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _again,
                          enabled: !loading,
                          obscureText: _hide,
                          textDirection: TextDirection.ltr,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: field(t.changePasswordConfirm),
                          validator: (v) =>
                              v != _next.text ? t.changePasswordMismatch : null,
                        ),
                        const SizedBox(height: 16),
                        if (state is LoginFailureState)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(
                              state.failure.code == 'VALIDATION_FAILED' ||
                                      state.failure.code ==
                                          'INVALID_CREDENTIALS'
                                  ? t.changePasswordRejected
                                  : t.failureText(state.failure),
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ),
                        FilledButton(
                          onPressed: loading ? null : _submit,
                          child: loading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2.5))
                              : Text(t.changePasswordSave),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
