import 'package:oktop_app/features/backup/domain/entities/backup_result.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/backup/domain/usecases/export_backup_usecase.dart';
import 'package:oktop_app/features/backup/presentation/cubit/backup_state.dart';

class BackupCubit extends Cubit<BackupState> {
  BackupCubit({required this.exportBackupUseCase})
      : super(BackupInitialState());

  final ExportBackupUseCase exportBackupUseCase;

  /// Grows with every start and every cancel: an answer of an older run is thrown away.
  var _run = 0;

  Future<void> export({BackupFormat format = BackupFormat.excel}) async {
    final run = ++_run;
    bool stale() => isClosed || run != _run;
    emit(BackupLoadingState());
    final result = await exportBackupUseCase(
        format: format,
        cancelled: stale,
        onProgress: (done, total) {
          if (!stale()) emit(BackupLoadingState(done: done, total: total));
        });
    if (stale()) return;
    result.fold(
      (f) => emit(BackupFailureState(code: f.code)),
      (written) => emit(BackupSuccessState(result: written)),
    );
  }

  void cancel() {
    _run++;
    emit(BackupInitialState());
  }
}
