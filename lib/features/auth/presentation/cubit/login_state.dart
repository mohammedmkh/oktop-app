import 'package:oktop_app/core/errors/failure.dart';

class LoginState {}

final class LoginInitial extends LoginState {}

final class LoginLoadingState extends LoginState {}

final class LoginSuccessState extends LoginState {}

final class LoginFailureState extends LoginState {
  final Failure failure;

  LoginFailureState({required this.failure});
}
