import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:oktop_app/features/auth/presentation/cubit/login_state.dart';

/// Same states as the sign-in: loading, success, or the failure to show.
class ChangePasswordCubit extends Cubit<LoginState> {
  ChangePasswordCubit({required this.changePasswordUseCase})
      : super(LoginInitial());

  final ChangePasswordUseCase changePasswordUseCase;

  Future<void> change({required String current, required String next}) async {
    if (state is LoginLoadingState) return;
    emit(LoginLoadingState());
    final result = await changePasswordUseCase(current: current, next: next);
    result.fold(
      (failure) => emit(LoginFailureState(failure: failure)),
      (_) => emit(LoginSuccessState()),
    );
  }
}
