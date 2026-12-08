import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_friends_map/data/model/user_profile.dart';
import 'package:my_friends_map/di/injection.dart';
import 'package:my_friends_map/presentation/map/cubit/map_cubit.dart';
import 'package:my_friends_map/utils/circle_avatar_marker.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';

class MapScreen extends StatelessWidget {
  final String? userId;

  const MapScreen({super.key, this.userId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<MapCubit>()..load(userId),
      child: MapView(userId: userId),
    );
  }
}

class MapView extends StatefulWidget {
  final String? userId;

  const MapView({super.key, this.userId});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final _controller = Completer<YandexMapController>();
  List<MapObject> _mapObjects = [];

  Future<void> _showUsers(List<UserProfile> users) async {
    final placemarks = <PlacemarkMapObject>[];
    for (final user in users) {
      placemarks.add(await _placemark(user));
    }

    setState(() {
      _mapObjects = [
        ClusterizedPlacemarkCollection(
          mapId: const MapObjectId('users'),
          radius: 40,
          minZoom: 16,
          placemarks: placemarks,
          onClusterAdded: (self, cluster) async => cluster.copyWith(
            appearance: cluster.appearance.copyWith(
              opacity: 1,
              icon: PlacemarkIcon.single(
                PlacemarkIconStyle(
                  image: BitmapDescriptor.fromAssetImage(
                    'assets/icon/cluster.png',
                  ),
                ),
              ),
              text: PlacemarkText(
                text: '${cluster.size}',
                style: const PlacemarkTextStyle(
                  size: 14,
                  color: Colors.white,
                  offsetFromIcon: false,
                ),
              ),
            ),
          ),
          onClusterTap: (self, cluster) =>
              _moveCamera(cluster.placemarks.map((p) => p.point).toList()),
        ),
      ];
    });

    await _moveCamera(
      users
          .map((u) => Point(latitude: u.latitude, longitude: u.longitude))
          .toList(),
    );
  }

  Future<PlacemarkMapObject> _placemark(UserProfile user) async {
    final avatar = await loadCircleAvatarMarker(user.avatarUrl);

    return PlacemarkMapObject(
      mapId: MapObjectId(user.id),
      point: Point(latitude: user.latitude, longitude: user.longitude),
      opacity: 1,
      icon: PlacemarkIcon.single(
        avatar != null
            ? PlacemarkIconStyle(
                image: BitmapDescriptor.fromBytes(avatar),
                scale: 0.8,
              )
            : PlacemarkIconStyle(
                image: BitmapDescriptor.fromAssetImage(
                  'assets/icon/marker.png',
                ),
                anchor: const Offset(0.5, 1),
              ),
      ),
      text: PlacemarkText(
        text: user.fullName,
        style: const PlacemarkTextStyle(
          placement: TextStylePlacement.bottom,
          size: 12,
          color: Colors.black,
          outlineColor: Colors.white,
        ),
      ),
    );
  }

  Future<void> _moveCamera(List<Point> points) async {
    if (points.isEmpty) return;
    final controller = await _controller.future;

    await controller.moveCamera(
      points.length == 1
          ? CameraUpdate.newCameraPosition(
              CameraPosition(target: points.first, zoom: 16),
            )
          : CameraUpdate.newGeometry(
              Geometry.fromPolyline(Polyline(points: points)),
            ),
      animation: const MapAnimation(duration: 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MapCubit, MapState>(
      listener: (context, state) {
        if (state is MapLoaded) _showUsers(state.users);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.userId == null ? 'All friends' : 'Location'),
        ),
        body: Stack(
          children: [
            YandexMap(
              mapObjects: _mapObjects,
              onMapCreated: _controller.complete,
            ),
            BlocBuilder<MapCubit, MapState>(
              builder: (context, state) => switch (state) {
                MapLoading() => const LinearProgressIndicator(),
                MapFailure(:final message) => Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(message, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton.tonal(
                            onPressed: () =>
                                context.read<MapCubit>().load(widget.userId),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                MapLoaded() => const SizedBox.shrink(),
              },
            ),
          ],
        ),
      ),
    );
  }
}
