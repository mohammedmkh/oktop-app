import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/currencies/presentation/cubit/currencies_cubit.dart';
import 'package:oktop_app/features/currencies/presentation/views/currency_picker.dart';
import 'package:oktop_app/features/ledger_setup/presentation/cubit/ledger_setup_cubit.dart';
import 'package:oktop_app/features/ledger_setup/presentation/cubit/ledger_setup_state.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The first-run setup: the currencies the vendor works in, and the cash he starts with. Two short questions; every
/// business gets the same notebook (income, expense, debts).
class LedgerSetupView extends StatelessWidget {
  const LedgerSetupView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocConsumer<LedgerSetupCubit, LedgerSetupState>(
      listener: (context, state) {
        if (state.done) context.go('/');
      },
      builder: (context, state) {
        final cubit = context.read<LedgerSetupCubit>();
        return Scaffold(
          appBar: AppBar(
            title: Text(t.setupWelcome),
            automaticallyImplyLeading: false,
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(t.setupCurrenciesTitle,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(color: AppColors.brand)),
                      const SizedBox(height: 12),
                      const CurrencyPicker(),
                      const SizedBox(height: 24),
                      Text(t.setupOpeningTitle,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(color: AppColors.brand)),
                      const SizedBox(height: 4),
                      Text(t.setupOpeningHelp,
                          style: TextStyle(color: Colors.grey.shade700)),
                      const SizedBox(height: 12),
                      // one field per currency the vendor keeps
                      BlocBuilder<CurrenciesCubit, CurrenciesState>(
                        builder: (context, c) => Column(
                          children: [
                            for (final code
                                in c.settings?.chosen ?? const <String>[])
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: TextField(
                                  enabled: !state.submitting,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  decoration: InputDecoration(
                                    labelText: t.setupOpeningField,
                                    suffixText: code,
                                  ),
                                  onChanged: (v) => cubit.setOpening(code, v),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (state.failureCode != null)
                        Text(t.failureText(Failure(code: state.failureCode!)),
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: FilledButton(
                    onPressed: state.submitting ? null : cubit.submit,
                    child: state.submitting
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5))
                        : Text(t.setupStart),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
