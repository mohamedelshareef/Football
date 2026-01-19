import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/admin_users_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AdminUserListScreen extends StatefulWidget {
  const AdminUserListScreen({super.key});

  @override
  State<AdminUserListScreen> createState() => _AdminUserListScreenState();
}

class _AdminUserListScreenState extends State<AdminUserListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AdminUsersBloc>().add(LoadUsers());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Users')),
      body: BlocBuilder<AdminUsersBloc, AdminUsersState>(
        builder: (context, state) {
          if (state is AdminUsersLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is AdminUsersError) {
            return Center(child: Text('Error: ${state.message}'));
          } else if (state is AdminUsersLoaded) {
            return ListView.builder(
              itemCount: state.users.length,
              itemBuilder: (context, index) {
                final user = state.users[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: user.avatarUrl != null
                        ? CachedNetworkImageProvider(user.avatarUrl!)
                        : null,
                    child: user.avatarUrl == null
                        ? Text(
                            (user.displayName ?? user.phone)
                                .substring(0, 1)
                                .toUpperCase(),
                          )
                        : null,
                  ),
                  title: Text(user.displayName ?? 'No Name'),
                  subtitle: Text(
                    '${user.phone} • ${user.totalPoints ?? 0} pts',
                  ),
                  trailing: DropdownButton<String>(
                    value: user.role,
                    items: ['USER', 'ADMIN']
                        .map(
                          (role) => DropdownMenuItem(
                            value: role,
                            child: Text(
                              role,
                              style: TextStyle(
                                fontWeight: user.role == role
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (newRole) {
                      if (newRole != null && newRole != user.role) {
                        context.read<AdminUsersBloc>().add(
                          UpdateUserRole(user.id, newRole),
                        );
                      }
                    },
                  ),
                );
              },
            );
          }
          return const Center(child: Text('Please wait...'));
        },
      ),
    );
  }
}
