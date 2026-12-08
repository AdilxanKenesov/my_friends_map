import 'package:my_friends_map/data/model/user_profile.dart';
import 'package:my_friends_map/domain/repository/user_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserRepositoryImpl implements UserRepository {
  static const _profilesTable = 'profiles';

  final SupabaseClient _supabase;

  UserRepositoryImpl(this._supabase);

  @override
  Future<List<UserProfile>> getUsers() async {
    final currentUserId = _supabase.auth.currentUser?.id;

    var query = _supabase.from(_profilesTable).select();
    if (currentUserId != null) {
      query = query.neq('id', currentUserId);
    }

    final data = await query.order('full_name');
    return data.map(UserProfile.fromJson).toList();
  }

  @override
  Future<UserProfile> getUserById(String id) async {
    final data = await _supabase
        .from(_profilesTable)
        .select()
        .eq('id', id)
        .single();
    return UserProfile.fromJson(data);
  }

  @override
  Future<UserProfile> getCurrentUser() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('User is not logged in');
    }
    return getUserById(userId);
  }
}
