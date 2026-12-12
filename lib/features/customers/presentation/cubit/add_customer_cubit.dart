import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/customers/domain/entities/phone_text.dart';
import 'package:oktop_app/features/customers/domain/repositories/phone_contacts_source.dart';
import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';

class AddCustomerState {
  const AddCustomerState({
    this.name = '',
    this.phone = '',
    this.saving = false,
    this.createdId,
    this.failureCode,
    this.pickedVersion = 0,
    this.kind,
  });

  /// `customer` or `trader`: asked first and required (Z209); `null` until the vendor picks.
  final String? kind;
  final String name;
  final String phone;
  final bool saving;

  /// Set when the customer was saved (a new one, or the one that already had this number).
  final String? createdId;
  final String? failureCode;

  /// Grows each time the vendor picks a contact, so the form fields refill with what was picked.
  final int pickedVersion;

  bool get canSave => kind != null && name.trim().isNotEmpty && !saving;

  AddCustomerState copyWith({
    String? name,
    String? phone,
    bool? saving,
    String? createdId,
    String? failureCode,
    bool clearFailure = false,
    int? pickedVersion,
    String? kind,
  }) =>
      AddCustomerState(
        kind: kind ?? this.kind,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        saving: saving ?? this.saving,
        createdId: createdId ?? this.createdId,
        failureCode: clearFailure ? null : (failureCode ?? this.failureCode),
        pickedVersion: pickedVersion ?? this.pickedVersion,
      );
}

/// Adding a customer: typed by hand, or taken from one of the phone's contacts and edited before it is saved.
class AddCustomerCubit extends Cubit<AddCustomerState> {
  AddCustomerCubit({required this.addCustomerUseCase, required this.contacts})
      : super(const AddCustomerState());

  final AddCustomerUseCase addCustomerUseCase;
  final PhoneContactsSource contacts;

  void setKind(String v) => emit(state.copyWith(kind: v));

  void setName(String v) => emit(state.copyWith(name: v));

  void setPhone(String v) => emit(state.copyWith(phone: v));

  /// Opens the phone's contact picker; the name and the number fill the form, and the vendor can change them.
  Future<void> pickFromContacts() async {
    emit(state.copyWith(clearFailure: true));
    final result = await contacts.pick();
    result.fold(
      (failure) => emit(state.copyWith(failureCode: failure.code)),
      (picked) {
        if (picked == null) return;
        emit(state.copyWith(
          name: picked.name,
          phone: cleanPhone(picked.phone),
          pickedVersion: state.pickedVersion + 1,
        ));
      },
    );
  }

  Future<void> save() async {
    if (!state.canSave) return;
    emit(state.copyWith(saving: true, clearFailure: true));
    final result = await addCustomerUseCase(
        name: state.name, phone: state.phone, kind: state.kind!);
    if (isClosed) return;
    result.fold(
      (f) => emit(state.copyWith(saving: false, failureCode: f.code)),
      (id) => emit(state.copyWith(saving: false, createdId: id)),
    );
  }
}
