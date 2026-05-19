import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/admin_users_provider.dart';

class UserManagementPage extends ConsumerStatefulWidget {
  const UserManagementPage({super.key});

  @override
  ConsumerState<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends ConsumerState<UserManagementPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(adminUsersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search users...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context).cardColor,
              ),
              onChanged: (val) {
                ref.read(adminUsersProvider.notifier).getUsers(query: val);
              },
            ),
          ),
        ),
      ),
      body: usersAsync.when(
        data: (users) => RefreshIndicator(
          onRefresh: () async => ref.read(adminUsersProvider.notifier).getUsers(),
          child: ListView.separated(
            itemCount: users.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final user = users[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: user.avatarUrl != null
                      ? NetworkImage(user.avatarUrl!)
                      : null,
                  child: user.avatarUrl == null ? Text(user.name[0]) : null,
                ),
                title: Text(user.name),
                subtitle: Text('${user.email} • ${user.role}'),
                trailing: PopupMenuButton(
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'role',
                      child: Text('Change Role'),
                    ),
                    const PopupMenuItem(
                      value: 'ban',
                      child: Text('Ban User'),
                    ),
                    const PopupMenuItem(
                      value: 'verify',
                      child: Text('Toggle Verification'),
                    ),
                  ],
                  onSelected: (val) {
                    if (val == 'role') {
                      _showRoleDialog(context, user.id, user.role);
                    } else if (val == 'ban') {
                      _toggleBan(user.id, false); // Simplified for now
                    } else if (val == 'verify') {
                      _toggleVerify(user.id, true);
                    }
                  },
                ),
              );
            },
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _showRoleDialog(BuildContext context, String userId, String currentRole) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change User Role'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Student'),
              onTap: () => _updateRole(context, userId, 'student'),
            ),
            ListTile(
              title: const Text('Moderator'),
              onTap: () => _updateRole(context, userId, 'moderator'),
            ),
            ListTile(
              title: const Text('Admin'),
              onTap: () => _updateRole(context, userId, 'admin'),
            ),
          ],
        ),
      ),
    );
  }

  void _updateRole(BuildContext context, String userId, String role) {
    ref.read(adminUsersProvider.notifier).updateUserRole(userId, role);
    Navigator.pop(context);
  }

  void _toggleBan(String userId, bool isBanned) {
    ref.read(adminUsersProvider.notifier).toggleUserBan(userId, isBanned);
  }

  void _toggleVerify(String userId, bool isVerified) {
    // Implement verification toggle logic in provider if needed
  }
}
