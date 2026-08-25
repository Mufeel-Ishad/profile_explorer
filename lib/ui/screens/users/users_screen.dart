import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:profile_explorer/providers/auth_provider.dart';
import 'package:profile_explorer/providers/theme_provider.dart';
import 'package:profile_explorer/providers/users_provider.dart';
import 'package:profile_explorer/ui/screens/profile/profile_detail_screen.dart';
import 'package:profile_explorer/ui/widgets/offline_banner.dart';
import 'package:profile_explorer/ui/widgets/state_views.dart';
import 'package:profile_explorer/ui/widgets/user_list_tile.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _scroll = ScrollController();
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<UsersProvider>().loadInitial();
    });
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 240) {
      context.read<UsersProvider>().loadMore();
    }
  }

  void _showActionErrorIfNeeded(UsersProvider users) {
    final message = users.actionError;
    if (message == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
      context.read<UsersProvider>().clearActionError();
    });
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.select((UsersProvider p) => p.loading);
    final users = context.select((UsersProvider p) => p.users);
    final error = context.select((UsersProvider p) => p.error);
    final actionError = context.select((UsersProvider p) => p.actionError);
    final loadingMore = context.select((UsersProvider p) => p.loadingMore);
    final isSearching = context.select((UsersProvider p) => p.isSearching);
    final me = context.select((AuthProvider p) => p.user);

    if (actionError != null) {
      _showActionErrorIfNeeded(context.read<UsersProvider>());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: () => context.read<ThemeProvider>().toggle(),
            icon: Icon(
              context.select((ThemeProvider p) => p.isDark)
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () => context.read<AuthProvider>().logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          if (me != null)
            ListTile(
              dense: true,
              leading: CircleAvatar(
                backgroundImage: me.image.isEmpty
                    ? null
                    : NetworkImage(me.image),
                child: me.image.isEmpty
                    ? Text(me.firstName.isEmpty ? '?' : me.firstName[0])
                    : null,
              ),
              title: Text('Signed in as ${me.fullName}'),
              subtitle: Text(me.email),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: 'Search users',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _search.clear();
                          context.read<UsersProvider>().setSearchQuery('');
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      ),
              ),
              onChanged: (value) {
                context.read<UsersProvider>().setSearchQuery(value);
                setState(() {});
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<UsersProvider>().refresh(),
              child: Builder(
                builder: (context) {
                  if (loading && users.isEmpty) {
                    return const UserListShimmer();
                  }
                  if (error != null && users.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.5,
                          child: ErrorView(
                            message: error,
                            onRetry: () => context
                                .read<UsersProvider>()
                                .loadInitial(forceNetwork: true),
                          ),
                        ),
                      ],
                    );
                  }
                  if (!loading && users.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.5,
                          child: EmptyView(
                            message: isSearching
                                ? 'No users match your search.'
                                : 'No users found.',
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    controller: _scroll,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: users.length + (loadingMore ? 1 : 0),
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      if (index >= users.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final user = users[index];
                      return UserListTile(
                        user: user,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  ProfileDetailScreen(userId: user.id),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
