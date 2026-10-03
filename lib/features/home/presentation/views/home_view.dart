import 'package:flutter/material.dart';
import 'package:oktop_app/core/functions/navigation.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// TEMPORARY placeholder: the real home (with the sync status and the dashboard) is task 3.6.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.appName)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: FilledButton.icon(
            onPressed: () => customNavigate(context, "/capture"),
            icon: const Icon(Icons.document_scanner),
            label: Text(t.capturePageButton),
          ),
        ),
      ),
    );
  }
}
