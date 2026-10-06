import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/currencies/domain/entities/currency_settings.dart';
import 'package:oktop_app/features/currencies/presentation/cubit/currencies_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Choose the currencies (at most three) and the default one. Every change is saved at once; the first chosen is the
/// default and shows a star. Needs a [CurrenciesCubit] above it.
class CurrencyPicker extends StatelessWidget {
  const CurrencyPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<CurrenciesCubit, CurrenciesState>(
      builder: (context, state) {
        final s = state.settings;
        if (s == null) return const Center(child: CircularProgressIndicator());
        final cubit = context.read<CurrenciesCubit>();
        final full = s.chosen.length >= maxBusinessCurrencies;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.settingsCurrenciesHelp,
                style: TextStyle(color: Colors.grey.shade700)),
            const SizedBox(height: 12),
            for (final c in s.available)
              _row(context, t, cubit, s, c, state.saving, full),
            if (state.failureCode != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(t.failureText(Failure(code: state.failureCode!)),
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
        );
      },
    );
  }

  Widget _row(BuildContext context, AppLocalizations t, CurrenciesCubit cubit,
      CurrencySettings s, CurrencyChoice c, bool saving, bool full) {
    final chosen = s.chosen.contains(c.code);
    final isDefault = s.defaultCode == c.code;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Checkbox(
          value: chosen,
          // the default cannot be unchecked; a fourth cannot be checked
          onChanged: saving || (!chosen && full) || isDefault
              ? null
              : (_) => cubit.toggle(c.code),
        ),
        title: Text('${c.label}  (${c.code}  ${c.symbol})'),
        subtitle: !chosen && full ? Text(t.currencyMaxReached) : null,
        trailing: chosen
            ? (isDefault
                ? Chip(
                    avatar: const Icon(Icons.star,
                        size: 16, color: AppColors.accent),
                    label: Text(t.currencyDefault),
                    visualDensity: VisualDensity.compact,
                  )
                : TextButton(
                    onPressed: saving ? null : () => cubit.makeDefault(c.code),
                    child: Text(t.currencyMakeDefault)))
            : null,
        onTap: saving || isDefault || (!chosen && full)
            ? null
            : () => cubit.toggle(c.code),
      ),
    );
  }
}
