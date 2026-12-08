import 'dart:io';

import 'package:geolocator/geolocator.dart';
import 'package:my_friends_map/data/model/user_profile.dart';
import 'package:my_friends_map/domain/repository/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepositoryImpl implements AuthRepository {
  static const _isActiveKey = 'is_user_active';
  static const _profilesTable = 'profiles';
  static const _avatarsBucket = 'avatars';
  static const _emailDomain = 'myfriendsmap.app';

  final SupabaseClient _supabase;
  final SharedPreferences _prefs;

  AuthRepositoryImpl(this._supabase, this._prefs);

  Future<void> _setActive(bool value) async {
    await _prefs.setBool(_isActiveKey, value);
  }

  String _toEmail(String username) =>
      '${username.trim().toLowerCase()}@$_emailDomain';

  String _requireUserId() {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const AuthException('User is not logged in');
    }
    return user.id;
  }

  @override
  Future<bool> isActive() async {
    final isActive = _prefs.getBool(_isActiveKey) ?? false;
    return isActive && _supabase.auth.currentSession != null;
  }

  @override
  Future<UserProfile> login({
    required String username,
    required String password,
  }) async {
    final response = await _supabase.auth.signInWithPassword(
      email: _toEmail(username),
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw const AuthException('Login failed');
    }

    final profile = await _getProfile(user.id);
    await _setActive(true);
    return profile;
  }

  @override
  Future<UserProfile> register({
    required String username,
    required String password,
    required File avatarFile,
  }) async {
    final response = await _supabase.auth.signUp(
      email: _toEmail(username),
      password: password,
    );
    final user = response.user;
    if (user == null || response.session == null) {
      throw const AuthException('Registration failed');
    }

    final avatarUrl = await _uploadAvatar(user.id, avatarFile);

    final profile = await _saveProfile(
      UserProfile(
        id: user.id,
        fullName: username.trim(),
        avatarUrl: avatarUrl,
        latitude: 0,
        longitude: 0,
      ),
    );
    await _setActive(true);
    return profile;
  }

  @override
  Future<UserProfile> updateUser({
    required UserProfile profile,
    File? newAvatarFile,
    bool updateLocation = false,
  }) async {
    final userId = _requireUserId();
    var updated = profile;

    if (newAvatarFile != null) {
      final avatarUrl = await _uploadAvatar(userId, newAvatarFile);
      updated = updated.copyWith(avatarUrl: avatarUrl);
    }

    if (updateLocation) {
      final position = await _getCurrentPosition();
      updated = updated.copyWith(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    }

    return _saveProfile(updated.copyWith(id: userId));
  }

  @override
  Future<void> logout() async {
    await _supabase.auth.signOut();
    await _setActive(false);
  }

  @override
  Future<void> deleteUser() async {
    final userId = _requireUserId();

    final storage = _supabase.storage.from(_avatarsBucket);
    final files = await storage.list(path: userId);
    if (files.isNotEmpty) {
      await storage.remove(files.map((f) => '$userId/${f.name}').toList());
    }

    await _supabase.from(_profilesTable).delete().eq('id', userId);
    await _supabase.rpc('delete_user');
    await _supabase.auth.signOut();
    await _setActive(false);
  }

  Future<UserProfile> _getProfile(String userId) async {
    final data = await _supabase
        .from(_profilesTable)
        .select()
        .eq('id', userId)
        .single();
    return UserProfile.fromJson(data);
  }

  Future<UserProfile> _saveProfile(UserProfile profile) async {
    final data = await _supabase
        .from(_profilesTable)
        .upsert(profile.toJson())
        .select()
        .single();
    return UserProfile.fromJson(data);
  }

  Future<String> _uploadAvatar(String userId, File file) async {
    final path = '$userId/avatar.jpg';
    final storage = _supabase.storage.from(_avatarsBucket);

    await storage.upload(
      path,
      file,
      fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'),
    );

    final url = storage.getPublicUrl(path);
    return '$url?t=${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<Position> _getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception('Location service is disabled');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('Location permission denied');
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }
}
