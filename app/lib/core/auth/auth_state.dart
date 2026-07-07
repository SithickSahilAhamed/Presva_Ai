import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_state.g.dart';

@Riverpod(keepAlive: true)
Stream<User?> authState(AuthStateRef ref) {
  return FirebaseAuth.instance.authStateChanges();
}

/// Holds the currently selected child profile ("Continue as [Child Name]").
/// A plain in-memory switch within the parent's single Firebase session —
/// not persisted across app restarts in Phase 1.
@Riverpod(keepAlive: true)
class ActiveChild extends _$ActiveChild {
  @override
  String? build() => null;

  void select(String? childId) => state = childId;
}
