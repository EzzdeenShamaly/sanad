import 'package:equatable/equatable.dart';

import '../data/auth_repository.dart';
import '../domain/app_user.dart';

enum AuthStatus { unknown, signedOut, submitting, signedIn }

class AuthState extends Equatable {
  const AuthState._({required this.status, this.user, this.failure});

  /// Before the saved session has been checked.
  const AuthState.unknown() : this._(status: AuthStatus.unknown);

  const AuthState.signedOut({AuthFailure? failure})
    : this._(status: AuthStatus.signedOut, failure: failure);

  const AuthState.submitting() : this._(status: AuthStatus.submitting);

  const AuthState.signedIn(AppUser user)
    : this._(status: AuthStatus.signedIn, user: user);

  final AuthStatus status;
  final AppUser? user;

  /// Why the last sign-in failed, shown on the sign-in page.
  final AuthFailure? failure;

  bool get isSignedIn => status == AuthStatus.signedIn && user != null;

  @override
  List<Object?> get props => [status, user, failure];
}
