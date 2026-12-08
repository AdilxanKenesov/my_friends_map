import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_friends_map/di/injection.dart';
import 'package:my_friends_map/presentation/login/login_screen.dart';
import 'package:my_friends_map/presentation/profile/cubit/profile_cubit.dart';
import 'package:my_friends_map/presentation/widgets/avatar_picker.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProfileCubit>()..load(),
      child: const ProfileView(),
    );
  }
}

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  Future<void> _confirmDelete(BuildContext context) async {
    final cubit = context.read<ProfileCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text(
          'Your profile and photo will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.deleteAccount();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state.status == ProfileStatus.signedOut) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (_) => false,
          );
          return;
        }
        final message = state.errorMessage;
        if (message != null && state.status != ProfileStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            final cubit = context.read<ProfileCubit>();
            final profile = state.profile;

            if (state.status == ProfileStatus.loading && profile == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (profile == null) {
              return Center(
                child: FilledButton.tonal(
                  onPressed: cubit.load,
                  child: const Text('Retry'),
                ),
              );
            }

            return SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AvatarPicker(
                          imageUrl: profile.avatarUrl,
                          enabled: !state.isBusy,
                          onPicked: cubit.changePhoto,
                        ),
                        if (state.isBusy)
                          const SizedBox(
                            width: 104,
                            height: 104,
                            child: CircularProgressIndicator(strokeWidth: 3),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    profile.fullName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: state.isBusy ? null : cubit.logout,
                      icon: const Icon(Icons.logout),
                      label: const Text('Log out'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 52,
                    child: TextButton.icon(
                      onPressed: state.isBusy
                          ? null
                          : () => _confirmDelete(context),
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete account'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
