import 'package:flutter/material.dart';
import 'package:oktop_app/features/currencies/presentation/views/currency_picker.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Settings → currencies.
class CurrenciesView extends StatelessWidget {
  const CurrenciesView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.settingsCurrencies)),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: CurrencyPicker(),
        ),
      ),
    );
  }
}
