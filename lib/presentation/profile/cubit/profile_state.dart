part of 'profile_cubit.dart';

enum ProfileStatus { loading, loaded, failure, signedOut }

final class ProfileState {
  final UserProfile? profile;
  final ProfileStatus status;
  final bool isBusy;
  final String? errorMessage;

  const ProfileState({
    this.profile,
    this.status = ProfileStatus.loading,
    this.isBusy = false,
    this.errorMessage,
  });

  ProfileState copyWith({
    UserProfile? profile,
    ProfileStatus? status,
    bool? isBusy,
    String? errorMessage,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      status: status ?? this.status,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: errorMessage,
    );
  }
}
