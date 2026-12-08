import 'package:get_it/get_it.dart';
import 'package:my_friends_map/data/repository_impl/auth_repository_impl.dart';
import 'package:my_friends_map/data/repository_impl/user_repository_impl.dart';
import 'package:my_friends_map/domain/repository/auth_repository.dart';
import 'package:my_friends_map/domain/repository/user_repository.dart';
import 'package:my_friends_map/presentation/contacts/bloc/contacts_bloc.dart';
import 'package:my_friends_map/presentation/login/cubit/login_cubit.dart';
import 'package:my_friends_map/presentation/map/cubit/map_cubit.dart';
import 'package:my_friends_map/presentation/profile/cubit/profile_cubit.dart';
import 'package:my_friends_map/presentation/register/cubit/register_cubit.dart';
import 'package:my_friends_map/presentation/splash/cubit/splash_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  await Supabase.initialize(
    url: 'https://oqotppzfkbmihbeqjhki.supabase.co',
    publishableKey: 'sb_publishable_DxNnCJ0O6GijtjiMaagQ8A_hIc0DfNW',
  );

  final prefs = await SharedPreferences.getInstance();

  getIt.registerSingleton<SupabaseClient>(Supabase.instance.client);
  getIt.registerSingleton<SharedPreferences>(prefs);

  getIt.registerLazySingleton<AuthRepository>(
    () =>
        AuthRepositoryImpl(getIt<SupabaseClient>(), getIt<SharedPreferences>()),
  );

  getIt.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(getIt<SupabaseClient>()),
  );

  getIt.registerFactory<SplashCubit>(
    () => SplashCubit(getIt<AuthRepository>()),
  );

  getIt.registerFactory<LoginCubit>(() => LoginCubit(getIt<AuthRepository>()));

  getIt.registerFactory<RegisterCubit>(
    () => RegisterCubit(getIt<AuthRepository>()),
  );

  getIt.registerFactory<ContactsBloc>(
    () => ContactsBloc(getIt<UserRepository>()),
  );

  getIt.registerFactory<MapCubit>(() => MapCubit(getIt<UserRepository>()));

  getIt.registerFactory<ProfileCubit>(
    () => ProfileCubit(getIt<UserRepository>(), getIt<AuthRepository>()),
  );
}
