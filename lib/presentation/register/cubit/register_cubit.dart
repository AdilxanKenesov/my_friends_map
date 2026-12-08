import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_friends_map/domain/repository/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  static const _minPasswordLength = 6;

  final AuthRepository _authRepository;

  RegisterCubit(this._authRepository) : super(const RegisterState());

  void usernameChanged(String value) {
    emit(state.copyWith(username: value, status: RegisterStatus.initial));
  }

  void passwordChanged(String value) {
    emit(state.copyWith(password: value, status: RegisterStatus.initial));
  }

  void avatarChanged(File file) {
    emit(state.copyWith(avatar: file, status: RegisterStatus.initial));
  }

  void togglePasswordVisibility() {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  Future<void> register() async {
    if (state.isLoading) return;

    final error = _validate();
    if (error != null) {
      emit(state.copyWith(status: RegisterStatus.failure, errorMessage: error));
      return;
    }

    emit(state.copyWith(status: RegisterStatus.loading));

    try {
      final profile = await _authRepository.register(
        username: state.username.trim(),
        password: state.password,
        avatarFile: state.avatar!,
      );
      try {
        await _authRepository.updateUser(
          profile: profile,
          updateLocation: true,
        );
      } catch (_) {}
      emit(state.copyWith(status: RegisterStatus.success));
    } on AuthException catch (e) {
      _fail(e.message);
    } on SocketException {
      _fail('No internet connection');
    } catch (_) {
      _fail('Something went wrong, please try again');
    }
  }

  void _fail(String message) {
    emit(state.copyWith(status: RegisterStatus.failure, errorMessage: message));
  }

  String? _validate() {
    if (state.avatar == null) {
      return 'Please choose a profile photo';
    }
    if (state.username.trim().isEmpty) {
      return 'Please enter a username';
    }
    if (state.password.length < _minPasswordLength) {
      return 'Password must be at least $_minPasswordLength characters';
    }
    return null;
  }
}
