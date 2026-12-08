part of 'register_cubit.dart';

enum RegisterStatus { initial, loading, success, failure }

final class RegisterState {
  final String username;
  final String password;
  final File? avatar;
  final bool isPasswordVisible;
  final RegisterStatus status;
  final String? errorMessage;

  const RegisterState({
    this.username = '',
    this.password = '',
    this.avatar,
    this.isPasswordVisible = false,
    this.status = RegisterStatus.initial,
    this.errorMessage,
  });

  bool get isLoading => status == RegisterStatus.loading;

  RegisterState copyWith({
    String? username,
    String? password,
    File? avatar,
    bool? isPasswordVisible,
    RegisterStatus? status,
    String? errorMessage,
  }) {
    return RegisterState(
      username: username ?? this.username,
      password: password ?? this.password,
      avatar: avatar ?? this.avatar,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}
