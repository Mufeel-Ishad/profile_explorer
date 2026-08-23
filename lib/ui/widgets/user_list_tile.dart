import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:profile_explorer/data/models/user_profile.dart';

class UserListTile extends StatelessWidget {
  const UserListTile({super.key, required this.user, required this.onTap});

  final UserProfile user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundImage: user.image.isEmpty
            ? null
            : CachedNetworkImageProvider(user.image),
        child: user.image.isEmpty
            ? Text(user.firstName.isEmpty ? '?' : user.firstName[0])
            : null,
      ),
      title: Text(user.fullName),
      subtitle: Text(user.email),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
