import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/current_user_provider.dart';

class ParentDashboardScreen extends ConsumerWidget {
  const ParentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parent Dashboard'),
        leading: BackButton(onPressed: () => context.go('/role-select')),
      ),
      body: currentUserAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (appUser) {
          final children = appUser?.children ?? [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Children', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              ...children.map((child) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.face),
                      title: Text(child.name),
                    ),
                  )),
              if (children.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('No children registered yet.'),
                ),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Register Child'),
                onPressed: () => context.go('/parent/register-child'),
              ),
            ],
          );
        },
      ),
    );
  }
}
