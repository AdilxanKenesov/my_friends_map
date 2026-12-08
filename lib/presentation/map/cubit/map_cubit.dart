import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_friends_map/data/model/user_profile.dart';
import 'package:my_friends_map/domain/repository/user_repository.dart';

part 'map_state.dart';

class MapCubit extends Cubit<MapState> {
  final UserRepository _userRepository;

  MapCubit(this._userRepository) : super(const MapLoading());

  Future<void> load(String? userId) async {
    emit(const MapLoading());
    try {
      final users = userId == null
          ? await _userRepository.getUsers()
          : [await _userRepository.getUserById(userId)];
      emit(MapLoaded(users.where((u) => u.hasLocation).toList()));
    } catch (_) {
      emit(const MapFailure('Could not load data'));
    }
  }
}
