import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';

class EntryDetailsState {
  const EntryDetailsState(
      {this.entry, this.context, this.loaded = false, this.failureCode});

  final EntryRecord? entry;
  final EntryFormContext? context;

  /// The first read is done (so a missing entry is not mistaken for "still loading").
  final bool loaded;
  final String? failureCode;
}

/// One entry: shown live, with its status changes and the answer to a possible duplicate.
class EntryDetailsCubit extends Cubit<EntryDetailsState> {
  final WatchEntryUseCase watchEntryUseCase;
  final GetEntryFormContextUseCase getEntryFormContextUseCase;
  final SetEntryStatusUseCase setEntryStatusUseCase;
  final ResolveDuplicateUseCase resolveDuplicateUseCase;
  final DeleteEntryForeverUseCase? deleteForeverUseCase;

  EntryDetailsCubit({
    this.deleteForeverUseCase,
    required this.watchEntryUseCase,
    required this.getEntryFormContextUseCase,
    required this.setEntryStatusUseCase,
    required this.resolveDuplicateUseCase,
  }) : super(const EntryDetailsState());

  StreamSubscription<EntryRecord?>? _subscription;
  late String _id;

  Future<void> load(String id) async {
    _id = id;
    final context = await getEntryFormContextUseCase();
    _subscription = watchEntryUseCase(id).listen((e) =>
        emit(EntryDetailsState(entry: e, context: context, loaded: true)));
  }

  Future<void> setStatus(String status) async {
    final result = await setEntryStatusUseCase(_id, status);
    result.fold((f) => emit(_with(f.code)), (_) {});
  }

  /// Erase this cancelled entry for good. `true` when it is gone.
  Future<bool> deleteForever() async {
    final use = deleteForeverUseCase;
    if (use == null) return false;
    final result = await use(_id);
    return result.fold((f) {
      emit(_with(f.code));
      return false;
    }, (_) => true);
  }

  /// [action]: `keep`, `discard` or `merge`.
  Future<void> resolveDuplicate(String action) async {
    final result = await resolveDuplicateUseCase(_id, action);
    result.fold((f) => emit(_with(f.code)), (_) {});
  }

  EntryDetailsState _with(String code) => EntryDetailsState(
      entry: state.entry,
      context: state.context,
      loaded: true,
      failureCode: code);

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
