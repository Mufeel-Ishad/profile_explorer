import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:profile_explorer/data/repositories/user_repository.dart';
import 'package:profile_explorer/providers/user_detail_provider.dart';
import 'package:profile_explorer/ui/screens/profile/edit_profile_screen.dart';
import 'package:profile_explorer/ui/widgets/offline_banner.dart';
import 'package:profile_explorer/ui/widgets/state_views.dart';

class ProfileDetailScreen extends StatelessWidget {
  const ProfileDetailScreen({super.key, required this.userId});

  final int userId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          UserDetailProvider(context.read<UserRepository>())..load(userId),
      child: _ProfileDetailBody(userId: userId),
    );
  }
}

class _ProfileDetailBody extends StatelessWidget {
  const _ProfileDetailBody({required this.userId});

  final int userId;

  @override
  Widget build(BuildContext context) {
    final profileLoading = context.select(
      (UserDetailProvider p) => p.profileLoading,
    );
    final profileError = context.select(
      (UserDetailProvider p) => p.profileError,
    );
    final profile = context.select((UserDetailProvider p) => p.profile);

    return Scaffold(
      appBar: AppBar(
        title: Text(profile?.fullName ?? 'Profile'),
        actions: [
          if (profile != null)
            IconButton(
              tooltip: 'Edit profile',
              onPressed: () async {
                final updated = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider.value(
                      value: context.read<UserDetailProvider>(),
                      child: const EditProfileScreen(),
                    ),
                  ),
                );
                if (updated == true && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        context.read<UserDetailProvider>().saveSuccess ??
                            'Profile updated',
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: profileLoading && profile == null
                ? const LoadingView(message: 'Loading profile...')
                : profileError != null && profile == null
                ? ErrorView(
                    message: profileError,
                    onRetry: () =>
                        context.read<UserDetailProvider>().loadProfile(userId),
                  )
                : profile == null
                ? const EmptyView(message: 'Profile not found.')
                : _ProfileContent(userId: userId),
          ),
        ],
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.userId});

  final int userId;

  @override
  Widget build(BuildContext context) {
    final profile = context.select((UserDetailProvider p) => p.profile)!;
    final postsLoading = context.select(
      (UserDetailProvider p) => p.postsLoading,
    );
    final postsError = context.select((UserDetailProvider p) => p.postsError);
    final posts = context.select((UserDetailProvider p) => p.posts);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: CircleAvatar(
            radius: 48,
            backgroundImage: profile.image.isEmpty
                ? null
                : CachedNetworkImageProvider(profile.image),
            child: profile.image.isEmpty
                ? Text(profile.firstName.isEmpty ? '?' : profile.firstName[0])
                : null,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          profile.fullName,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text(
          '@${profile.username}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        _section(context, 'Contact', [
          _row('Email', profile.email),
          _row('Phone', profile.phone),
        ]),
        _section(context, 'Address', [_row('Location', profile.address.full)]),
        _section(context, 'Company', [
          _row('Name', profile.company.name),
          _row('Title', profile.company.title),
          _row('Department', profile.company.department),
        ]),
        _section(context, 'Physical', [
          _row('Age', '${profile.age}'),
          _row('Gender', profile.gender),
          _row('Birth date', profile.birthDate),
          _row('Blood group', profile.bloodGroup),
          _row('Height', '${profile.height}'),
          _row('Weight', '${profile.weight}'),
          _row('Eye color', profile.eyeColor),
          _row('Hair', '${profile.hair.color} / ${profile.hair.type}'),
          _row('University', profile.university),
        ]),
        const SizedBox(height: 8),
        Text('Posts', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        if (postsLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (postsError != null)
          ErrorView(
            message: postsError,
            onRetry: () => context.read<UserDetailProvider>().loadPosts(userId),
          )
        else if (posts.isEmpty)
          const EmptyView(
            message: 'No posts for this user.',
            icon: Icons.article_outlined,
          )
        else
          ...posts.map(
            (post) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(post.body),
                    const SizedBox(height: 8),
                    Text(
                      '👍 ${post.likes}  ·  👎 ${post.dislikes}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _section(BuildContext context, String title, List<Widget> rows) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...rows,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value.isEmpty ? '—' : value)),
        ],
      ),
    );
  }
}
