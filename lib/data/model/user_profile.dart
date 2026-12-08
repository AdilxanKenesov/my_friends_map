class UserProfile {
  final String id;
  final String fullName;
  final String avatarUrl;
  final double latitude;
  final double longitude;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.avatarUrl,
    required this.latitude,
    required this.longitude,
  });

  bool get hasLocation => latitude != 0 || longitude != 0;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      fullName: (json['full_name'] as String?) ?? '',
      avatarUrl: (json['avatar_url'] as String?) ?? '',
      latitude: ((json['latitude'] as num?) ?? 0).toDouble(),
      longitude: ((json['longitude'] as num?) ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  UserProfile copyWith({
    String? id,
    String? fullName,
    String? avatarUrl,
    double? latitude,
    double? longitude,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
