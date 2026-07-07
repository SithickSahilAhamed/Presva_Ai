import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_state.dart';

class ChildHomeScreen extends ConsumerWidget {
  const ChildHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PRESVA'),
        leading: IconButton(
          icon: const Icon(Icons.switch_account),
          tooltip: 'Switch profile',
          onPressed: () {
            ref.read(activeChildProvider.notifier).select(null);
            context.go('/role-select');
          },
        ),
      ),
      body: const Center(
        child: Text(
          'Child App — coming in a later phase\n(AI Companion, Routines, Learning, Mood, Tasks, Rewards)',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
