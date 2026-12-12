import 'package:oktop_app/features/backup/domain/entities/backup_result.dart';

class BackupState {}

final class BackupInitialState extends BackupState {}

final class BackupLoadingState extends BackupState {
  BackupLoadingState({this.done = 0, this.total = 0});

  /// Entries read from the server so far, out of how many.
  final int done;
  final int total;
}

final class BackupSuccessState extends BackupState {
  BackupSuccessState({required this.result});

  final BackupResult result;
}

final class BackupFailureState extends BackupState {
  BackupFailureState({required this.code});

  final String code;
}
