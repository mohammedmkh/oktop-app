import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/presentation/cubit/recent_entries_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// TEMPORARY: a short list of the latest entries, to see what saving a page did. The full ledger (days, search,
/// details) replaces it in the manual entry phase.
class RecentEntriesView extends StatelessWidget {
  const RecentEntriesView({super.key});

  static Color _color(String status) => switch (status) {
        'confirmed' => AppColors.confirmed,
        'debt' => AppColors.debt,
        _ => AppColors.unconfirmed,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.recentTitle)),
      body: BlocBuilder<RecentEntriesCubit, List<EntryItem>?>(
        builder: (context, entries) {
          if (entries == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (entries.isEmpty) return Center(child: Text(t.recentEmpty));
          return ListView.separated(
            itemCount: entries.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final e = entries[i];
              // 2 decimals until the currency table is read here (the real list does)
              final amount = '${Money.format(e.amount, exponent: 2)} ${e.currency}';
              return ListTile(
                leading: CircleAvatar(
                  radius: 6,
                  backgroundColor: _color(e.status),
                ),
                title: Text(e.name.isEmpty ? t.unknownName : e.name),
                subtitle: Text(e.businessDate),
                trailing: Text(amount,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
              );
            },
          );
        },
      ),
    );
  }
}
