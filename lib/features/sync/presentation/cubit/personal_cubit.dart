import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_info_usecase.dart';

/// Is this a personal notebook (Z240)? One answer for the whole app, so a screen that speaks of customers and traders
/// can say «people» instead. `false` until the server says so.
class PersonalCubit extends Cubit<bool> {
  PersonalCubit({required WatchPersonalUseCase watchPersonalUseCase})
      : super(false) {
    _sub = watchPersonalUseCase().listen(emit);
  }

  late final StreamSubscription<bool> _sub;

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
