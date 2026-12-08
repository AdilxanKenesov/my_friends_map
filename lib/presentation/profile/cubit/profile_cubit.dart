import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_friends_map/data/model/user_profile.dart';
import 'package:my_friends_map/domain/repository/auth_repository.dart';
import 'package:my_friends_map/domain/repository/user_repository.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final UserRepository _userRepository;
  final AuthRepository _authRepository;

  ProfileCubit(this._userRepository, this._authRepository)
    : super(const ProfileState());

  Future<void> load() async {
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      final profile = await _userRepository.getCurrentUser();
      emit(state.copyWith(profile: profile, status: ProfileStatus.loaded));
    } catch (_) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: 'Could not load profile',
        ),
      );
    }
  }

  Future<void> changePhoto(File file) async {
    final profile = state.profile;
    if (profile == null || state.isBusy) return;

    emit(state.copyWith(isBusy: true));
    try {
      final updated = await _authRepository.updateUser(
        profile: profile,
        newAvatarFile: file,
      );
      emit(state.copyWith(profile: updated, isBusy: false));
    } catch (_) {
      emit(
        state.copyWith(isBusy: false, errorMessage: 'Could not update photo'),
      );
    }
  }

  Future<void> logout() async {
    if (state.isBusy) return;
    emit(state.copyWith(isBusy: true));
    try {
      await _authRepository.logout();
      emit(state.copyWith(isBusy: false, status: ProfileStatus.signedOut));
    } catch (_) {
      emit(state.copyWith(isBusy: false, errorMessage: 'Could not log out'));
    }
  }

  Future<void> deleteAccount() async {
    if (state.isBusy) return;
    emit(state.copyWith(isBusy: true));
    try {
      await _authRepository.deleteUser();
      emit(state.copyWith(isBusy: false, status: ProfileStatus.signedOut));
    } catch (_) {
      emit(
        state.copyWith(isBusy: false, errorMessage: 'Could not delete account'),
      );
    }
  }
}
