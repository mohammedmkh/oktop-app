import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/entries/presentation/cubit/trash_cubit.dart';
import 'package:oktop_app/features/entries/presentation/entries_texts.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The cancelled entries. Tap one to edit it, restore it or erase it for good; or empty the whole trash.
class TrashView extends StatelessWidget {
  const TrashView({super.key});

  Future<void> _confirmEmpty(BuildContext context) async {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<TrashCubit>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.trashEmptyAllTitle),
        content: Text(t.trashEmptyAllBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(t.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(t.trashEmptyAll)),
        ],
      ),
    );
    if (yes == true) await cubit.emptyAll();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<TrashCubit, TrashState>(
      builder: (context, state) {
        final entries = state.entries;
        return Scaffold(
          appBar: AppBar(
            title: Text(t.trashTitle),
            actions: [
              if (entries != null && entries.isNotEmpty)
                TextButton(
                  onPressed: state.working ? null : () => _confirmEmpty(context),
                  child: Text(t.trashEmptyAll),
                ),
            ],
          ),
          body: entries == null
              ? const Center(child: CircularProgressIndicator())
              : entries.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(t.trashEmpty, textAlign: TextAlign.center),
                      ),
                    )
                  : ListView(
                      children: [
                        if (state.working) const LinearProgressIndicator(),
                        if (state.failedCount > 0)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                            child: Text(
                                t.trashSomeFailed('${state.failedCount}'),
                                style: const TextStyle(color: AppColors.debt)),
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: Text(t.trashHint,
                              style: Theme.of(context).textTheme.bodySmall),
                        ),
                        for (final e in entries)
                          ListTile(
                            leading: const CircleAvatar(
                              radius: 18,
                              backgroundColor: Color(0x1F6B7280),
                              child: Icon(Icons.delete_outline,
                                  size: 18, color: AppColors.voided),
                            ),
                            title: Text(
                                e.name.isNotEmpty
                                    ? e.name
                                    : (e.note.trim().isNotEmpty
                                        ? e.note.trim()
                                        : t.unknownName),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                            subtitle: Text([
                              e.businessDate,
                              if (e.entryKind == 'payment')
                                t.entryKindIncome
                              else
                                t.entryKind(e.entryKind),
                            ].join('  •  ')),
                            trailing: Text(
                                '${Money.format(e.amount, exponent: e.exponent)} ${e.currency}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.voided)),
                            onTap: () => context.push('/entries/${e.id}'),
                          ),
                      ],
                    ),
        );
      },
    );
  }
}
