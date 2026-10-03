class TemplateParams {
  final String id;
  TemplateParams({required this.id});
}

class UserParams {
  final String id;
  UserParams({required this.id});
}

class LoginParams {
  final String email;
  final String password;

  LoginParams({
    required this.email,
    required this.password,
  });

  // هذه مهمة جداً عشان الـ API يعرف يقرأهم كـ Body
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }
}

class SignupParams {
  final String name;
  final String? lastname;
  final String email;
  final String password;

  SignupParams({
    required this.name,
    this.lastname,
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'firstName': name, // <--- هان غيرناها لتطابق الباك إند
      if (lastname != null)
        'lastName': lastname, // <--- وهان كمان غيرناها لتطابق الباك إند
      'email': email,
      'password': password,
    };
  }
}

class ResetPasswordParams {
  final String email;

  ResetPasswordParams({
    required this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
    };
  }
}

class PostParams {
  final String id;
  PostParams({required this.id});
}
