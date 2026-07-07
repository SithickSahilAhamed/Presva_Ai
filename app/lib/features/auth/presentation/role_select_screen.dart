import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/auth/current_user_provider.dart';

class RoleSelectScreen extends ConsumerWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Who\'s using PRESVA?'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: currentUserAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (appUser) {
          final children = appUser?.children ?? [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.supervisor_account),
                  title: const Text('Parent Dashboard'),
                  onTap: () => context.go('/parent'),
                ),
              ),
              const SizedBox(height: 12),
              ...children.map(
                (child) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.face),
                    title: Text('Continue as ${child.name}'),
                    onTap: () {
                      ref.read(activeChildProvider.notifier).select(child.id);
                      context.go('/child');
                    },
                  ),
                ),
              ),
              if (children.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: Text(
                    'No children registered yet. Open Parent Dashboard to register one.',
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
