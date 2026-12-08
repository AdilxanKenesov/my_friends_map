part of 'login_cubit.dart';

enum LoginStatus { initial, loading, success, failure }

final class LoginState {
  final String username;
  final String password;
  final bool isPasswordVisible;
  final LoginStatus status;
  final String? errorMessage;

  const LoginState({
    this.username = '',
    this.password = '',
    this.isPasswordVisible = false,
    this.status = LoginStatus.initial,
    this.errorMessage,
  });

  bool get isLoading => status == LoginStatus.loading;

  LoginState copyWith({
    String? username,
    String? password,
    bool? isPasswordVisible,
    LoginStatus? status,
    String? errorMessage,
  }) {
    return LoginState(
      username: username ?? this.username,
      password: password ?? this.password,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}
