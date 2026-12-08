import 'package:my_friends_map/data/model/user_profile.dart';

abstract interface class UserRepository {
  Future<List<UserProfile>> getUsers();
  Future<UserProfile> getUserById(String id);

  Future<UserProfile> getCurrentUser();
}
