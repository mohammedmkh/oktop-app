import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:oktop_app/features/auth/presentation/cubit/login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final LoginUseCase loginUseCase;

  LoginCubit({required this.loginUseCase}) : super(LoginInitial());

  Future<void> login({required String email, required String password}) async {
    if (state is LoginLoadingState) return;
    emit(LoginLoadingState());
    final result = await loginUseCase(email: email, password: password);
    result.fold(
      (failure) => emit(LoginFailureState(failure: failure)),
      (_) => emit(LoginSuccessState()),
    );
  }
}
