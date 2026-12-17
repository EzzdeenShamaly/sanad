import '../../auth/domain/user_role.dart';
import '../domain/account.dart';

/// Why an account action failed.
enum UsersFailure {
  /// "An account with this email already exists".
  emailExists,

  /// The signed-in user is not an active administrator.
  notAllowed,

  /// No connection or an unexpected server error.
  network,
}

class UsersException implements Exception {
  const UsersException(this.failure);

  final UsersFailure failure;

  @override
  String toString() => 'UsersException($failure)';
}

/// Account management for the administrator (US-02).
///
/// Accounts are never deleted: they are deactivated, so the history they
/// recorded stays in the system.
abstract class UsersRepository {
  Future<List<Account>> fetchAccounts();

  /// Creates the account and returns it. Throws [UsersException].
  Future<Account> createAccount({
    required String fullName,
    required String email,
    required String password,
    required UserRole role,
  });

  Future<void> changeRole({required String accountId, required UserRole role});

  Future<void> setActive({required String accountId, required bool active});
}
