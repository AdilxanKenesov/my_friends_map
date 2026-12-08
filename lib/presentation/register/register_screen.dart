import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_friends_map/di/injection.dart';
import 'package:my_friends_map/presentation/contacts/contacts_screen.dart';
import 'package:my_friends_map/presentation/register/cubit/register_cubit.dart';
import 'package:my_friends_map/presentation/widgets/avatar_picker.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RegisterCubit>(),
      child: const RegisterView(),
    );
  }
}

class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterCubit, RegisterState>(
      listenWhen: (previous, current) =>
          previous.status != current.status || current.errorMessage != null,
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        switch (state.status) {
          case RegisterStatus.failure:
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.errorMessage ?? 'Error')),
              );
          case RegisterStatus.success:
            messenger.hideCurrentSnackBar();
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const ContactsScreen()),
              (_) => false,
            );
          case RegisterStatus.initial:
          case RegisterStatus.loading:
            break;
        }
      },
      child: Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: const _RegisterForm(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RegisterForm extends StatelessWidget {
  const _RegisterForm();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RegisterCubit>();
    final state = context.watch<RegisterCubit>().state;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: AvatarPicker(
            avatar: state.avatar,
            enabled: !state.isLoading,
            onPicked: cubit.avatarChanged,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Sign up',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 32),
        TextField(
          enabled: !state.isLoading,
          onChanged: cubit.usernameChanged,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'Username',
            prefixIcon: Icon(Icons.person_outline),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          enabled: !state.isLoading,
          onChanged: cubit.passwordChanged,
          onSubmitted: (_) => cubit.register(),
          obscureText: !state.isPasswordVisible,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline),
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              onPressed: cubit.togglePasswordVisibility,
              icon: Icon(
                state.isPasswordVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: state.isLoading ? null : cubit.register,
            child: state.isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : const Text('Sign up'),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: state.isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Already have an account? Log in'),
        ),
      ],
    );
  }
}
