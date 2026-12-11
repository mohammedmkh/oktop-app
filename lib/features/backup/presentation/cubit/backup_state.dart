class BackupState {}

final class BackupInitialState extends BackupState {}

final class BackupLoadingState extends BackupState {}

final class BackupSuccessState extends BackupState {
  BackupSuccessState({required this.path});

  final String path;
}

final class BackupFailureState extends BackupState {
  BackupFailureState({required this.errMessage});

  final String errMessage;
}
