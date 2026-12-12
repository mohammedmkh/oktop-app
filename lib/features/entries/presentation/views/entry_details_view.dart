import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/functions/custom_toast.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entry_details_cubit.dart';
import 'package:oktop_app/features/entries/presentation/entries_texts.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// One entry: its values, a tap to change its status, the answer to a possible duplicate, and editing.
class EntryDetailsView extends StatelessWidget {
  const EntryDetailsView({super.key});

  /// Sends what was just recorded if there is a connection.
  void _sync(BuildContext context) => context.read<SyncCubit>().syncSoon();

  Future<void> _confirmVoid(BuildContext context, String id) async {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<EntryDetailsCubit>();
    // what the undo needs once this screen is gone
    final messenger = ScaffoldMessenger.of(context);
    final sync = context.read<SyncCubit>();
    final setStatus = getIt<SetEntryStatusUseCase>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.entryVoidTitle),
        content: Text(t.entryVoidBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(t.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(t.entryVoid)),
        ],
      ),
    );
    if (yes == true) {
      await cubit.setStatus('void');
      sync.syncSoon();
      // no trash: the entry is cancelled, and one tap brings it back for a few seconds
      messenger.showSnackBar(SnackBar(
        duration: const Duration(seconds: 6),
        persist:
            false, // a bar with an action stays until dismissed, unless told not to
        content: Text(t.entryVoidedDone),
        action: SnackBarAction(
          label: t.entryUndo,
          onPressed: () async {
            await setStatus(id, 'confirmed');
            sync.syncSoon();
          },
        ),
      ));
      if (context.mounted) context.pop();
    }
  }

  Future<void> _confirmDeleteForever(BuildContext context) async {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<EntryDetailsCubit>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.trashDeleteForeverTitle),
        content: Text(t.trashDeleteForeverBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(t.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(t.trashDeleteForever)),
        ],
      ),
    );
    if (yes != true) return;
    final gone = await cubit.deleteForever();
    if (gone && context.mounted) {
      showToast(t.trashDeleted);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocConsumer<EntryDetailsCubit, EntryDetailsState>(
      listenWhen: (a, b) =>
          b.failureCode != null && a.failureCode != b.failureCode,
      listener: (context, s) =>
          showToast(t.failureText(Failure(code: s.failureCode!))),
      builder: (context, s) {
        final e = s.entry;
        final ctx = s.context;
        if (!s.loaded || ctx == null) {
          return Scaffold(
              appBar: AppBar(),
              body: const Center(child: CircularProgressIndicator()));
        }
        if (e == null) {
          return Scaffold(
              appBar: AppBar(), body: Center(child: Text(t.ledgerEmpty)));
        }
        final cubit = context.read<EntryDetailsCubit>();
        final isVoid = e.status == 'void';
        // a day of the cashier is the shop's books, not something typed here: read only
        final fromTill = e.source == 'till';
        final amount =
            '${Money.format(e.amount, exponent: ctx.exponentOf(e.currency))} ${e.currency}';
        return Scaffold(
          appBar: AppBar(
            title: Text(t.entryDetailsTitle),
            actions: [
              if (!fromTill)
                IconButton(
                  tooltip: t.entryEdit,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () =>
                      context.push('/entries/${e.id}/edit', extra: e),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Text(amount,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 16),
              if (e.duplicateState == 'suspected')
                _DuplicateBanner(onAction: (a) async {
                  await cubit.resolveDuplicate(a);
                  if (context.mounted) _sync(context);
                }),
              _line(context, t.reviewFieldDate, e.businessDate),
              if (e.name.isNotEmpty)
                _line(
                    context,
                    ctx.debts ? t.reviewFieldCustomer : t.reviewFieldName,
                    e.contactRemoved ? t.personRemovedName(e.name) : e.name),
              if (e.phone.isNotEmpty)
                _line(context, t.reviewFieldPhone, e.phone),
              if (t.entryKind(e.entryKind).isNotEmpty)
                _line(context, '', t.entryKind(e.entryKind)),
              if (e.note.isNotEmpty) _line(context, t.reviewFieldNote, e.note),
              for (final c in ctx.extraColumns)
                if ((e.fields[c.key] ?? '').isNotEmpty)
                  _line(context, c.label, e.fields[c.key]!),
              _line(
                  context,
                  '',
                  fromTill
                      ? t.entrySourceTill
                      : e.source == 'capture'
                          ? t.entrySourceCapture
                          : t.entrySourceManual),
              const Divider(height: 32),
              if (fromTill)
                const SizedBox.shrink()
              else if (isVoid) ...[
                OutlinedButton.icon(
                  onPressed: () async {
                    await cubit.setStatus('confirmed');
                    if (context.mounted) _sync(context);
                  },
                  icon: const Icon(Icons.restore),
                  label: Text(t.entryRestore),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  style:
                      OutlinedButton.styleFrom(foregroundColor: AppColors.debt),
                  onPressed: () => _confirmDeleteForever(context),
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: Text(t.trashDeleteForever),
                ),
              ] else
                OutlinedButton.icon(
                  style:
                      OutlinedButton.styleFrom(foregroundColor: AppColors.debt),
                  onPressed: () => _confirmVoid(context, e.id),
                  icon: const Icon(Icons.block),
                  label: Text(t.entryVoid),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _line(BuildContext context, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (label.isNotEmpty)
              SizedBox(
                width: 110,
                child: Text(label,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.outline)),
              ),
            Expanded(child: Text(value)),
          ],
        ),
      );
}

class _DuplicateBanner extends StatelessWidget {
  const _DuplicateBanner({required this.onAction});

  final void Function(String action) onAction;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Card(
      color: AppColors.unconfirmed.withValues(alpha: 0.12),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.entryDuplicateTitle,
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                    onPressed: () => onAction('keep'),
                    child: Text(t.entryDuplicateKeep)),
                OutlinedButton(
                    onPressed: () => onAction('discard'),
                    child: Text(t.entryDuplicateDiscard)),
                OutlinedButton(
                    onPressed: () => onAction('merge'),
                    child: Text(t.entryDuplicateMerge)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
