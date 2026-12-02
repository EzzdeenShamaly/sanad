import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../domain/app_user.dart';
import '../domain/user_role.dart';
import 'auth_repository.dart';

/// [AuthRepository] backed by Supabase Auth and the `profiles` table.
///
/// Expected table (created by the first migration):
/// `profiles(id uuid references auth.users, full_name text, role text, is_active bool)`.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<AppUser?> currentUser() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    try {
      return await _loadProfile(user);
    } on AuthException {
      await _client.auth.signOut();
      return null;
    }
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final sb.AuthResponse response;
    try {
      response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } on sb.AuthApiException catch (e) {
      if (e.code == 'invalid_credentials' || e.statusCode == '400') {
        throw const AuthException(AuthFailure.invalidCredentials);
      }
      throw const AuthException(AuthFailure.network);
    } on sb.AuthException {
      throw const AuthException(AuthFailure.network);
    }

    final user = response.user;
    if (user == null) throw const AuthException(AuthFailure.invalidCredentials);

    try {
      return await _loadProfile(user);
    } on AuthException {
      await _client.auth.signOut();
      rethrow;
    }
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  Future<AppUser> _loadProfile(sb.User user) async {
    final Map<String, dynamic>? row;
    try {
      row = await _client
          .from('profiles')
          .select('full_name, role, is_active')
          .eq('id', user.id)
          .maybeSingle();
    } on sb.PostgrestException {
      throw const AuthException(AuthFailure.network);
    }

    final role = UserRole.fromValue(row?['role'] as String?);
    if (row == null || role == null) {
      throw const AuthException(AuthFailure.missingProfile);
    }
    if (row['is_active'] == false) {
      throw const AuthException(AuthFailure.accountDeactivated);
    }

    return AppUser(
      id: user.id,
      email: user.email ?? '',
      fullName: (row['full_name'] as String?) ?? '',
      role: role,
    );
  }
}
