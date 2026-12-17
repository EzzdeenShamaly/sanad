import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanad/features/auth/cubit/auth_cubit.dart';
import 'package:sanad/features/auth/cubit/auth_state.dart';
import 'package:sanad/features/auth/data/auth_repository.dart';
import 'package:sanad/features/auth/domain/app_user.dart';
import 'package:sanad/features/auth/domain/user_role.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

const _admin = AppUser(
  id: 'u1',
  email: 'admin@sanad.test',
  fullName: 'مدير تجريبي',
  role: UserRole.admin,
);

void main() {
  late _MockAuthRepository repository;

  setUp(() => repository = _MockAuthRepository());

  group('restoreSession', () {
    blocTest<AuthCubit, AuthState>(
      'is signed in when a saved session exists',
      setUp: () => when(repository.currentUser).thenAnswer((_) async => _admin),
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.restoreSession(),
      expect: () => [const AuthState.signedIn(_admin)],
    );

    blocTest<AuthCubit, AuthState>(
      'is signed out when there is no session',
      setUp: () => when(repository.currentUser).thenAnswer((_) async => null),
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.restoreSession(),
      expect: () => [const AuthState.signedOut()],
    );
  });

  group('signIn', () {
    blocTest<AuthCubit, AuthState>(
      'goes to signed in with the role on correct credentials',
      setUp: () => when(
        () => repository.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => _admin),
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.signIn(email: 'admin@sanad.test', password: 'x'),
      expect: () => [
        const AuthState.submitting(),
        const AuthState.signedIn(_admin),
      ],
    );

    for (final failure in AuthFailure.values) {
      blocTest<AuthCubit, AuthState>(
        'shows the $failure message when the sign-in is refused',
        setUp: () => when(
          () => repository.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenThrow(AuthException(failure)),
        build: () => AuthCubit(repository),
        act: (cubit) => cubit.signIn(email: 'a@b.c', password: 'x'),
        expect: () => [
          const AuthState.submitting(),
          AuthState.signedOut(failure: failure),
        ],
      );
    }
  });

  blocTest<AuthCubit, AuthState>(
    'signOut clears the session even when the server call fails',
    setUp: () => when(repository.signOut).thenThrow(Exception('offline')),
    build: () => AuthCubit(repository),
    seed: () => const AuthState.signedIn(_admin),
    act: (cubit) async {
      try {
        await cubit.signOut();
      } catch (_) {}
    },
    expect: () => [const AuthState.signedOut()],
  );
}
