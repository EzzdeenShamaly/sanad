import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/strings.dart';
import '../auth/cubit/auth_cubit.dart';
import '../auth/domain/user_role.dart';

/// The first page of each role. The real content of each page comes in the
/// sprints of its feature (dashboard: Sprint 5, distribution: Sprint 4,
/// family page: Sprint 3).
class RoleHomePage extends StatelessWidget {
  const RoleHomePage({super.key, required this.role});

  final UserRole role;

  String get _title => switch (role) {
    UserRole.admin => 'لوحة مدير المخيم',
    UserRole.distributor => 'شاشة التوزيع',
    UserRole.familyHead => 'صفحة الأسرة',
  };

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state.user;
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          TextButton.icon(
            key: const Key('home.signOut'),
            onPressed: () => context.read<AuthCubit>().signOut(),
            icon: const Icon(Icons.logout),
            label: const Text(AppStrings.signOut),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'أهلاً ${user?.fullName ?? ''}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text('الدور: ${role.label}'),
            if (role == UserRole.admin) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('home.users'),
                onPressed: () => context.go('/admin/users'),
                icon: const Icon(Icons.manage_accounts),
                label: const Text(AppStrings.users),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('home.families'),
                onPressed: () => context.go('/admin/families'),
                icon: const Icon(Icons.groups),
                label: const Text(AppStrings.familyRegistry),
              ),
            ],
            if (role == UserRole.distributor) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('home.searchFamily'),
                onPressed: () => context.go('/distribution/search'),
                icon: const Icon(Icons.search),
                label: const Text(AppStrings.searchFamily),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
