import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_friends_map/data/model/user_profile.dart';
import 'package:my_friends_map/di/injection.dart';
import 'package:my_friends_map/presentation/contacts/bloc/contacts_bloc.dart';
import 'package:my_friends_map/presentation/map/map_screen.dart';
import 'package:my_friends_map/presentation/profile/profile_screen.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ContactsBloc>()..add(const ContactsStarted()),
      child: const ContactsView(),
    );
  }
}

class ContactsView extends StatelessWidget {
  const ContactsView({super.key});

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<ContactsBloc>();
    final next = bloc.stream.first;
    bloc.add(const ContactsRefreshed());
    await next;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Show all on map',
        onPressed: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const MapScreen())),
        child: const Icon(Icons.map_outlined),
      ),
      body: BlocBuilder<ContactsBloc, ContactsState>(
        builder: (context, state) => switch (state) {
          ContactsLoading() => const Center(child: CircularProgressIndicator()),
          ContactsFailure(:final message) => _ErrorView(
            message: message,
            onRetry: () =>
                context.read<ContactsBloc>().add(const ContactsStarted()),
          ),
          ContactsLoaded(:final users) => RefreshIndicator(
            onRefresh: () => _refresh(context),
            child: users.isEmpty
                ? const _EmptyView()
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.only(
                      top: 8,
                      bottom: 88 + MediaQuery.paddingOf(context).bottom,
                    ),
                    itemCount: users.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, indent: 80),
                    itemBuilder: (context, index) => _ContactTile(
                      user: users[index],
                      onTap: users[index].hasLocation
                          ? () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    MapScreen(userId: users[index].id),
                              ),
                            )
                          : null,
                    ),
                  ),
          ),
        },
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final UserProfile user;
  final VoidCallback? onTap;

  const _ContactTile({required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final name = user.fullName.isEmpty ? 'Unnamed' : user.fullName;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        radius: 26,
        backgroundColor: colorScheme.primaryContainer,
        foregroundImage: user.avatarUrl.isNotEmpty
            ? NetworkImage(user.avatarUrl)
            : null,
        child: Text(
          name[0].toUpperCase(),
          style: TextStyle(
            color: colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Row(
        children: [
          Icon(
            user.hasLocation
                ? Icons.location_on_outlined
                : Icons.location_off_outlined,
            size: 16,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(user.hasLocation ? 'Show on map' : 'No location'),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.6,
          child: Center(
            child: Icon(
              Icons.people_outline,
              size: 80,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 56,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
