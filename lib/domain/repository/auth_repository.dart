import 'dart:io';

import 'package:my_friends_map/data/model/user_profile.dart';

abstract interface class AuthRepository {
  Future<UserProfile> login({
    required String username,
    required String password,
  });

  Future<UserProfile> register({
    required String username,
    required String password,
    required File avatarFile,
  });

  Future<void> deleteUser();

  Future<UserProfile> updateUser({
    required UserProfile profile,
    File? newAvatarFile,
    bool updateLocation = false,
  });

  Future<void> logout();

  Future<bool> isActive();
}
