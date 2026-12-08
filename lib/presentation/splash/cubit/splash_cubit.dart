import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_friends_map/domain/repository/auth_repository.dart';

part 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  static const _minDuration = Duration(seconds: 2);

  final AuthRepository _authRepository;

  SplashCubit(this._authRepository) : super(const SplashLoading());

  Future<void> checkAuth() async {
    emit(const SplashLoading());

    final isActiveFuture = _authRepository.isActive();
    await Future<void>.delayed(_minDuration);

    bool isActive;
    try {
      isActive = await isActiveFuture;
    } catch (_) {
      isActive = false;
    }

    if (isClosed) return;
    emit(
      isActive ? const SplashAuthenticated() : const SplashUnauthenticated(),
    );
  }
}
