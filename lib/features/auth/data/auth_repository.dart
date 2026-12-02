import '../domain/app_user.dart';

/// Why a sign-in attempt failed.
enum AuthFailure {
  /// Wrong email or password.
  invalidCredentials,

  /// The account exists but the administrator deactivated it.
  accountDeactivated,

  /// The account has no profile or no valid role yet.
  missingProfile,

  /// No connection or an unexpected server error.
  network,
}

class AuthException implements Exception {
  const AuthException(this.failure);

  final AuthFailure failure;

  @override
  String toString() => 'AuthException($failure)';
}

/// Everything the app needs from the authentication backend.
///
/// The app talks only to this interface, so the screens and the cubit can be
/// tested with a fake repository and no Supabase project.
abstract class AuthRepository {
  /// The user of the saved session, or null when nobody is signed in.
  Future<AppUser?> currentUser();

  /// Signs in and returns the user with their role.
  /// Throws [AuthException] when the sign-in is refused.
  Future<AppUser> signIn({required String email, required String password});

  Future<void> signOut();
}
