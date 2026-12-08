import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_friends_map/domain/repository/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  static const _minPasswordLength = 6;

  final AuthRepository _authRepository;

  LoginCubit(this._authRepository) : super(const LoginState());

  void usernameChanged(String value) {
    emit(state.copyWith(username: value, status: LoginStatus.initial));
  }

  void passwordChanged(String value) {
    emit(state.copyWith(password: value, status: LoginStatus.initial));
  }

  void togglePasswordVisibility() {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  Future<void> login() async {
    if (state.isLoading) return;

    final error = _validate();
    if (error != null) {
      emit(state.copyWith(status: LoginStatus.failure, errorMessage: error));
      return;
    }

    emit(state.copyWith(status: LoginStatus.loading));

    try {
      final profile = await _authRepository.login(
        username: state.username.trim(),
        password: state.password,
      );
      try {
        await _authRepository.updateUser(
          profile: profile,
          updateLocation: true,
        );
      } catch (_) {}
      emit(state.copyWith(status: LoginStatus.success));
    } on AuthException catch (e) {
      _fail(e.message);
    } on SocketException {
      _fail('No internet connection');
    } catch (_) {
      _fail('Something went wrong, please try again');
    }
  }

  void _fail(String message) {
    emit(state.copyWith(status: LoginStatus.failure, errorMessage: message));
  }

  String? _validate() {
    if (state.username.trim().isEmpty) {
      return 'Please enter a username';
    }
    if (state.password.length < _minPasswordLength) {
      return 'Password must be at least $_minPasswordLength characters';
    }
    return null;
  }
}
