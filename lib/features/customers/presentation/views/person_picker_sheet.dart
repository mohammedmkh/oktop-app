import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/utils/arabic_search.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/person_avatar.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/presentation/views/customer_view.dart';
import 'package:oktop_app/features/sync/presentation/cubit/personal_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// «على من؟»: the quick debt (or quick purchase) first asks who, then opens the amount screen with that person's name
/// and balance. The people are the list already on screen (the latest entry first); a new one goes to the add screen.
class PersonPickerSheet extends StatefulWidget {
  const PersonPickerSheet(
      {super.key, required this.people, required this.traders});

  final List<CustomerItem> people;
  final bool traders;

  static Future<void> show(BuildContext context,
          {required List<CustomerItem> people, required bool traders}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: AppColors.background,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (_) => PersonPickerSheet(people: people, traders: traders),
      );

  @override
  State<PersonPickerSheet> createState() => _PersonPickerSheetState();
}

class _PersonPickerSheetState extends State<PersonPickerSheet> {
  var _search = '';

  void _go(String path) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push(path);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final q = _search.trim();
    final shown = [
      for (final c in widget.people)
        if (matchesSearch(q, name: c.name, phone: c.phone)) c
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                  widget.traders ? t.pickTraderTitle : t.pickPersonTitle,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  hintText: t.pickPersonSearch,
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.brandSoft,
                child: Icon(Icons.person_add_alt_1, color: AppColors.brand),
              ),
              title: Text(
                  widget.traders
                      ? t.pickTraderNew
                      : (context.read<PersonalCubit>().state
                          ? t.pickPersonNewP
                          : t.pickPersonNew),
                  style: const TextStyle(
                      color: AppColors.brand, fontWeight: FontWeight.w600)),
              onTap: () => _go(
                  '/customers/new?kind=${widget.traders ? 'trader' : 'customer'}'),
            ),
            const Divider(height: 1),
            Expanded(
              child: shown.isEmpty
                  ? Center(
                      child: Text(t.pickPersonNone,
                          style: const TextStyle(color: AppColors.ink3)))
                  : ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (context, i) {
                        final c = shown[i];
                        final owed = c.owed
                            .map((b) => Money.show(b.amount,
                                exponent: b.exponent, currency: b.currency))
                            .join(' + ');
                        return ListTile(
                          leading: PersonAvatar(name: c.name, size: 40),
                          title: Text(c.name),
                          subtitle: c.phone.isEmpty
                              ? null
                              : Text(c.phone,
                                  textDirection: TextDirection.ltr,
                                  textAlign: TextAlign.end),
                          trailing: owed.isEmpty
                              ? null
                              : Text(owed,
                                  style: TextStyle(
                                      color: widget.traders
                                          ? AppColors.payable
                                          : AppColors.expense,
                                      fontWeight: FontWeight.w600)),
                          onTap: () =>
                              _go(CustomerView.newEntryPath(c, 'debt')),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
