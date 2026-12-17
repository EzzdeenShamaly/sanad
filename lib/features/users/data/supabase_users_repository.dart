import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../auth/domain/user_role.dart';
import '../domain/account.dart';
import 'users_repository.dart';

/// [UsersRepository] backed by the `admin_users` view, the admin SQL
/// functions and the `create-user` Edge Function.
class SupabaseUsersRepository implements UsersRepository {
  SupabaseUsersRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<List<Account>> fetchAccounts() async {
    try {
      final rows = await _client
          .from('admin_users')
          .select('id, email, full_name, role, is_active')
          .order('created_at');
      return [for (final row in rows) ?_toAccount(row)];
    } on sb.PostgrestException catch (e) {
      throw _fromPostgrest(e);
    } catch (_) {
      throw const UsersException(UsersFailure.network);
    }
  }

  @override
  Future<Account> createAccount({
    required String fullName,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'create-user',
        body: {
          'full_name': fullName.trim(),
          'email': email.trim().toLowerCase(),
          'password': password,
          'role': role.value,
        },
      );
      final data = response.data as Map<String, dynamic>;
      return Account(
        id: data['id'] as String,
        email: email.trim().toLowerCase(),
        fullName: fullName.trim(),
        role: role,
        isActive: true,
      );
    } on sb.FunctionException catch (e) {
      throw UsersException(switch (e.status) {
        409 => UsersFailure.emailExists,
        403 => UsersFailure.notAllowed,
        _ => UsersFailure.network,
      });
    } catch (_) {
      throw const UsersException(UsersFailure.network);
    }
  }

  @override
  Future<void> changeRole({
    required String accountId,
    required UserRole role,
  }) => _rpc('admin_set_role', {'target': accountId, 'new_role': role.value});

  @override
  Future<void> setActive({required String accountId, required bool active}) =>
      _rpc('admin_set_active', {'target': accountId, 'active': active});

  Future<void> _rpc(String name, Map<String, dynamic> params) async {
    try {
      await _client.rpc<void>(name, params: params);
    } on sb.PostgrestException catch (e) {
      throw _fromPostgrest(e);
    } catch (_) {
      throw const UsersException(UsersFailure.network);
    }
  }

  static UsersException _fromPostgrest(sb.PostgrestException e) =>
      UsersException(
        e.code == '42501' ? UsersFailure.notAllowed : UsersFailure.network,
      );

  static Account? _toAccount(Map<String, dynamic> row) {
    final role = UserRole.fromValue(row['role'] as String?);
    if (role == null) return null;
    return Account(
      id: row['id'] as String,
      email: (row['email'] as String?) ?? '',
      fullName: (row['full_name'] as String?) ?? '',
      role: role,
      isActive: row['is_active'] as bool? ?? true,
    );
  }
}
