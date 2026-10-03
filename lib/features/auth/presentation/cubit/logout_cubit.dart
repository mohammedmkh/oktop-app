import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:oktop_app/features/auth/presentation/cubit/login_state.dart';

/// Signing out reuses the login states: loading, success (back to the login screen) or a failure with its code.
class LogoutCubit extends Cubit<LoginState> {
  final LogoutUseCase logoutUseCase;

  LogoutCubit({required this.logoutUseCase}) : super(LoginInitial());

  Future<void> logout() async {
    if (state is LoginLoadingState) return;
    emit(LoginLoadingState());
    final result = await logoutUseCase();
    result.fold(
      (failure) => emit(LoginFailureState(failure: failure)),
      (_) => emit(LoginSuccessState()),
    );
  }
}
