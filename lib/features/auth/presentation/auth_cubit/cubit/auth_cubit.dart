import 'package:oktop_app/core/params/params.dart';
import 'package:oktop_app/features/auth/domain/usecases/login_usecase.dart'; // افترض مسار الـ Use case
import 'package:oktop_app/features/auth/domain/usecases/signup_usecase.dart';
import 'package:oktop_app/features/auth/domain/usecases/resetpassword_usecase.dart';
import 'package:oktop_app/features/auth/presentation/auth_cubit/cubit/auth_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthState> {
  // حقن الـ Use Cases هنا
  final LogInUseCase loginUseCase;
  final SignUpUseCase signupUseCase;
  final ResetpasswordUseCase resetPasswordUseCase;

  AuthCubit({
    required this.loginUseCase,
    required this.signupUseCase,
    required this.resetPasswordUseCase,
  }) : super(AuthInitial());

  // المتغيرات الخاصة بالواجهة وإدخال البيانات (ظلت كما هي لتخدم الـ UI بسهولة)
  String? fristName;
  String? lastName;
  String? emailAddress;
  String? password;
  bool? termsAndConditionCheckBoxValue = false;
  bool? obscurePasswordTextValue = true;

  GlobalKey<FormState> signupFormKey = GlobalKey();
  GlobalKey<FormState> signinFormKey = GlobalKey();
  GlobalKey<FormState> forgotPasswordFormKey = GlobalKey();

  // 1. عملية التسجيل (Signup) باستخدام الـ Use Case
  Future<void> signUpWithEmailAndPassword() async {
    emit(SignupLoadingState());

    // تجهيز الـ Params
    final params = SignupParams(
      name: fristName!,
      lastname: lastName,
      email: emailAddress!,
      password: password!,
    );

    // استدعاء الـ Use Case
    final result = await signupUseCase(params: params);

    // التعامل مع النتيجة باستخدام fold (Left = Failure, Right = Success)
    result.fold(
      (failure) => emit(SignupFailureState(errMessage: failure.errMessage)),
      (userEntity) => emit(SignupSuccessState()),
    );
  }

  // 2. عملية تسجيل الدخول (Signin) باستخدام الـ Use Case
  Future<void> sigInWithEmailAndPassword() async {
    emit(SigninLoadingState());

    final params = LoginParams(
      email: emailAddress!,
      password: password!,
    );

    final result = await loginUseCase(params: params);

    result.fold(
      (failure) => emit(SigninFailureState(errMessage: failure.errMessage)),
      (userEntity) => emit(SigninSuccessState()),
    );
  }

  // 3. إعادة تعيين كلمة المرور باستخدام الـ Use Case
  Future<void> resetPasswordWithLink() async {
    emit(ResetPasswordLoadingState());

    final params = ResetPasswordParams(
      email: emailAddress!,
    );

    final result = await resetPasswordUseCase(params: params);

    result.fold(
      (failure) =>
          emit(ResetPasswordFailureState(errMessage: failure.errMessage)),
      (_) => emit(ResetPasswordSuccessState()),
    );
  }

  // دوال التحكم بالواجهة (تغير الـ Checkbox وإظهار/إخفاء الباسورد) تبقى كما هي لأنها تخص الـ UI فقط
  void updateTermsAndConditionCheckBox({required newValue}) {
    termsAndConditionCheckBoxValue = newValue;
    emit(TermsAndConditionUpdateState());
  }

  void obscurePasswordText() {
    obscurePasswordTextValue = !obscurePasswordTextValue!;
    emit(ObscurePasswordTextUpdateState());
  }
}
