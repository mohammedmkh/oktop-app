import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/customers/domain/entities/deleted_person.dart';
import 'package:oktop_app/features/customers/presentation/cubit/deleted_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The deleted people: the only place they are seen, and where one is brought back with their balance.
class DeletedView extends StatelessWidget {
  const DeletedView({super.key});

  Future<void> _restore(BuildContext context, DeletedPerson person) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final sync = context.read<SyncCubit>();
    final failure = await context.read<DeletedCubit>().restore(person.id);
    messenger.showSnackBar(SnackBar(
        content: Text(failure == null
            ? t.deletedRestored(person.name)
            : t.failureText(failure))));
    if (failure == null) sync.syncSoon();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.deletedTitle)),
      body: BlocBuilder<DeletedCubit, List<DeletedPerson>?>(
        builder: (context, people) {
          if (people == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (people.isEmpty) {
            return Center(
                child: Text(t.deletedEmpty,
                    style: const TextStyle(color: AppColors.ink2)));
          }
          return ListView.separated(
            itemCount: people.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final p = people[i];
              final closed = [
                for (final c in p.closed)
                  (c.amount > 0 ? t.deletedLoss : t.deletedGain)(Money.show(
                      c.amount.abs(),
                      exponent: c.exponent,
                      currency: c.currency))
              ].join(' · ');
              final d = p.deletedAt;
              return ListTile(
                title: Text(p.name),
                subtitle: Text([
                  if (closed.isNotEmpty) closed,
                  '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
                ].join('  •  ')),
                trailing: TextButton(
                    onPressed: () => _restore(context, p),
                    child: Text(t.deletedRestore)),
              );
            },
          );
        },
      ),
    );
  }
}
