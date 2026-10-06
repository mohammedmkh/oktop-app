import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/customers/presentation/cubit/add_customer_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Add a customer: from the phone's contacts (name and number come filled, the vendor corrects them) or by typing.
class AddCustomerView extends StatelessWidget {
  const AddCustomerView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocConsumer<AddCustomerCubit, AddCustomerState>(
      listenWhen: (a, b) => a.createdId != b.createdId,
      listener: (context, state) {
        // to the customer's page, which replaces this form
        if (state.createdId != null) {
          context.pushReplacement('/customers/${state.createdId}');
        }
      },
      builder: (context, s) {
        final cubit = context.read<AddCustomerCubit>();
        return Scaffold(
          appBar: AppBar(title: Text(t.addCustomerTitle)),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      OutlinedButton.icon(
                        onPressed: s.saving ? null : cubit.pickFromContacts,
                        icon: const Icon(Icons.contacts_outlined,
                            color: AppColors.brand),
                        label: Text(t.addCustomerFromContacts),
                      ),
                      const SizedBox(height: 16),
                      // refilled when a contact is picked
                      TextFormField(
                        key: ValueKey('name-${s.pickedVersion}'),
                        initialValue: s.name,
                        enabled: !s.saving,
                        textInputAction: TextInputAction.next,
                        decoration:
                            InputDecoration(labelText: t.addCustomerName),
                        onChanged: cubit.setName,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: ValueKey('phone-${s.pickedVersion}'),
                        initialValue: s.phone,
                        enabled: !s.saving,
                        keyboardType: TextInputType.phone,
                        decoration:
                            InputDecoration(labelText: t.addCustomerPhone),
                        onChanged: cubit.setPhone,
                      ),
                      if (s.failureCode != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                              s.failureCode == 'CONTACTS_DENIED'
                                  ? t.addCustomerDenied
                                  : s.failureCode == 'NAME_REQUIRED'
                                      ? t.addCustomerNameRequired
                                      : t.failureText(
                                          Failure(code: s.failureCode!)),
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.error)),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: FilledButton(
                    onPressed: s.canSave ? cubit.save : null,
                    child: s.saving
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5))
                        : Text(t.addCustomerConfirm),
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
