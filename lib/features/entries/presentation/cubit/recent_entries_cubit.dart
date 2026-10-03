import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/usecases/watch_recent_entries_usecase.dart';

/// The latest entries; `null` until the first read.
class RecentEntriesCubit extends Cubit<List<EntryItem>?> {
  final WatchRecentEntriesUseCase watchRecentEntriesUseCase;

  RecentEntriesCubit({required this.watchRecentEntriesUseCase}) : super(null) {
    _subscription = watchRecentEntriesUseCase().listen(emit);
  }

  late final StreamSubscription<List<EntryItem>> _subscription;

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
