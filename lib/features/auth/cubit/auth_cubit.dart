import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthState.unknown());

  final AuthRepository _repository;

  /// Restores the saved session when the app starts.
  Future<void> restoreSession() async {
    try {
      final user = await _repository.currentUser();
      emit(
        user == null ? const AuthState.signedOut() : AuthState.signedIn(user),
      );
    } catch (_) {
      emit(const AuthState.signedOut());
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    if (state.status == AuthStatus.submitting) return;
    emit(const AuthState.submitting());
    try {
      final user = await _repository.signIn(email: email, password: password);
      emit(AuthState.signedIn(user));
    } on AuthException catch (e) {
      emit(AuthState.signedOut(failure: e.failure));
    } catch (_) {
      emit(const AuthState.signedOut(failure: AuthFailure.network));
    }
  }

  Future<void> signOut() async {
    try {
      await _repository.signOut();
    } finally {
      // The session is cleared on the device even if the server call fails.
      emit(const AuthState.signedOut());
    }
  }
}
