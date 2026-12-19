import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/features/customers/domain/entities/phone_text.dart';
import 'package:oktop_app/features/customers/presentation/widgets/phone_field.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/customers/presentation/cubit/add_customer_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/personal_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Adding a person: first «زبون أم تاجر؟» (required), then the name and the phone (typed, or from the phone's contacts).
class AddCustomerView extends StatelessWidget {
  const AddCustomerView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocConsumer<AddCustomerCubit, AddCustomerState>(
      listenWhen: (a, b) => a.createdId != b.createdId,
      listener: (context, state) {
        // to the person's page, which replaces this form
        if (state.createdId != null) {
          context.pushReplacement('/customers/${state.createdId}');
        }
      },
      builder: (context, s) {
        final cubit = context.read<AddCustomerCubit>();
        // a personal notebook has people, not customers and traders: nothing to ask (Z240)
        final personal = context.watch<PersonalCubit>().state;
        if (personal && s.kind == null) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => cubit.setKind('customer'));
        }
        final trader = s.kind == 'trader';
        return Scaffold(
          backgroundColor: AppColors.paper,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      Material(
                        color: AppColors.paperCard,
                        shape: const CircleBorder(
                            side: BorderSide(color: AppColors.paperLine)),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => context.pop(),
                          child: const SizedBox(
                              width: 38,
                              height: 38,
                              child: Icon(Icons.arrow_back_rounded,
                                  size: 19, color: AppColors.ink2)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(t.addPersonTitle,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                Expanded(
                  // the fields of the paper look: warm, round, a deep edge on the one being typed
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      inputDecorationTheme: InputDecorationTheme(
                        filled: true,
                        fillColor: AppColors.paperCard,
                        labelStyle: const TextStyle(color: AppColors.ink3),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide:
                                const BorderSide(color: AppColors.paperLine)),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                                color: AppColors.deep, width: 2)),
                        disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide:
                                const BorderSide(color: AppColors.paperLine)),
                      ),
                    ),
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (!personal) ...[
                          Text(t.addPersonAsk,
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _KindCard(
                                  icon: Icons.person_outline,
                                  title: t.kindCustomer,
                                  hint: t.kindCustomerHint,
                                  selected: s.kind == 'customer',
                                  onTap: s.saving
                                      ? null
                                      : () => cubit.setKind('customer'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _KindCard(
                                  icon: Icons.local_shipping_outlined,
                                  title: t.kindTrader,
                                  hint: t.kindTraderHint,
                                  selected: trader,
                                  onTap: s.saving
                                      ? null
                                      : () => cubit.setKind('trader'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                        ],
                        // refilled when a contact is picked
                        TextFormField(
                          key: ValueKey('name-${s.pickedVersion}'),
                          initialValue: s.name,
                          enabled: !s.saving,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                              labelText:
                                  trader ? t.addTraderName : t.addCustomerName),
                          onChanged: cubit.setName,
                        ),
                        const SizedBox(height: 10),
                        PhoneField(
                          value: s.phone,
                          enabled: !s.saving,
                          label: t.addCustomerPhone,
                          onChanged: cubit.setPhone,
                        ),
                        const SizedBox(height: 4),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                                foregroundColor: AppColors.deep,
                                textStyle: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600)),
                            onPressed: s.saving ? null : cubit.pickFromContacts,
                            icon: const Icon(Icons.contacts_outlined),
                            label: Text(t.addCustomerFromContacts),
                          ),
                        ),
                        if (s.failureCode != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                                s.failureCode == 'CONTACTS_DENIED'
                                    ? t.addCustomerDenied
                                    : s.failureCode == 'NAME_REQUIRED'
                                        ? t.addCustomerNameRequired
                                        : t.failureText(
                                            Failure(code: s.failureCode!)),
                                style:
                                    const TextStyle(color: AppColors.expense)),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: AppColors.deep,
                        shape: const StadiumBorder(),
                        minimumSize: const Size.fromHeight(50),
                        textStyle: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    onPressed:
                        s.canSave ? () => _save(context, cubit, s.phone) : null,
                    child: s.saving
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5))
                        : Text(s.kind == null
                            ? t.addPersonPickKind
                            : trader
                                ? t.addTraderConfirm
                                : t.addCustomerConfirm),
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

/// A number that looks short or long is said before saving, never refused.
Future<void> _save(
    BuildContext context, AddCustomerCubit cubit, String phone) async {
  if (oddPhoneLength(phone)) {
    final t = AppLocalizations.of(context)!;
    final go = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        content: Text(t.personPhoneLength),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(d).pop(false),
              child: Text(t.cancel)),
          TextButton(
              onPressed: () => Navigator.of(d).pop(true),
              child: Text(t.personSaveAnyway)),
        ],
      ),
    );
    if (go != true) return;
  }
  await cubit.save();
}

class _KindCard extends StatelessWidget {
  const _KindCard({
    required this.icon,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.ink;
    return Material(
      color: selected ? AppColors.deep : AppColors.paperCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side:
            BorderSide(color: selected ? AppColors.deep : AppColors.paperLine),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon,
                  color: selected ? Colors.white : AppColors.deep, size: 22),
              const SizedBox(height: 4),
              Text(title,
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700, color: fg)),
              const SizedBox(height: 2),
              Text(hint,
                  style: TextStyle(
                      fontSize: 11.5,
                      height: 1.6,
                      color: fg.withValues(alpha: .75))),
            ],
          ),
        ),
      ),
    );
  }
}
