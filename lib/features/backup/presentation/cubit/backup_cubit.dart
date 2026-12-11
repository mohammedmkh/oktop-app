import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/backup/domain/usecases/export_backup_usecase.dart';
import 'package:oktop_app/features/backup/presentation/cubit/backup_state.dart';

class BackupCubit extends Cubit<BackupState> {
  BackupCubit({required this.exportBackupUseCase})
      : super(BackupInitialState());

  final ExportBackupUseCase exportBackupUseCase;

  Future<void> export() async {
    emit(BackupLoadingState());
    final result = await exportBackupUseCase();
    if (isClosed) return;
    result.fold(
      (f) => emit(BackupFailureState(errMessage: f.errMessage)),
      (path) => emit(BackupSuccessState(path: path)),
    );
  }
}
