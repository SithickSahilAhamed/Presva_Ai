import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../api/api_client.dart';
import 'app_user.dart';
import 'auth_state.dart';

part 'current_user_provider.g.dart';

/// Backend-resolved profile for the signed-in Firebase user. Null means the
/// Firebase user exists but hasn't called POST /auth/register yet (404 from
/// the backend) — the caller should route to registration in that case.
@riverpod
Future<AppUser?> currentUser(CurrentUserRef ref) async {
  final firebaseUser = await ref.watch(authStateProvider.future);
  if (firebaseUser == null) return null;

  final dio = ref.watch(apiClientProvider);
  try {
    final response = await dio.get('/auth/me');
    return AppUser.fromJson(response.data as Map<String, dynamic>);
  } on DioException catch (e) {
    if (e.response?.statusCode == 404) return null;
    rethrow;
  }
}

/// Registers the signed-in Firebase user as a Parent in the backend, then
/// invalidates currentUserProvider so it re-fetches the newly created profile.
Future<void> registerCurrentUser(WidgetRef ref) async {
  final dio = ref.read(apiClientProvider);
  await dio.post('/auth/register');
  ref.invalidate(currentUserProvider);
}
