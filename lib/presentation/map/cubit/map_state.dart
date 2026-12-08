part of 'map_cubit.dart';

sealed class MapState {
  const MapState();
}

final class MapLoading extends MapState {
  const MapLoading();
}

final class MapLoaded extends MapState {
  final List<UserProfile> users;

  const MapLoaded(this.users);
}

final class MapFailure extends MapState {
  final String message;

  const MapFailure(this.message);
}
