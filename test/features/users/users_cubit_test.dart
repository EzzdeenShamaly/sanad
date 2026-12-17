import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanad/features/auth/domain/user_role.dart';
import 'package:sanad/features/users/cubit/users_cubit.dart';
import 'package:sanad/features/users/cubit/users_state.dart';
import 'package:sanad/features/users/data/users_repository.dart';
import 'package:sanad/features/users/domain/account.dart';

class _MockUsersRepository extends Mock implements UsersRepository {}

const _distributor = Account(
  id: 'd1',
  email: 'distributor@sanad.test',
  fullName: 'موزّع تجريبي',
  role: UserRole.distributor,
  isActive: true,
);

void main() {
  setUpAll(() => registerFallbackValue(UserRole.admin));

  late _MockUsersRepository repository;
  setUp(() => repository = _MockUsersRepository());

  blocTest<UsersCubit, UsersState>(
    'load shows the accounts',
    setUp: () =>
        when(repository.fetchAccounts).thenAnswer((_) async => [_distributor]),
    build: () => UsersCubit(repository),
    act: (cubit) => cubit.load(),
    expect: () => [
      const UsersState(),
      const UsersState(status: UsersStatus.ready, accounts: [_distributor]),
    ],
  );

  blocTest<UsersCubit, UsersState>(
    'load shows an error when offline',
    setUp: () => when(
      repository.fetchAccounts,
    ).thenThrow(const UsersException(UsersFailure.network)),
    build: () => UsersCubit(repository),
    act: (cubit) => cubit.load(),
    expect: () => [
      const UsersState(),
      const UsersState(
        status: UsersStatus.error,
        failure: UsersFailure.network,
      ),
    ],
  );

  group('createAccount', () {
    test('adds the new account to the list', () async {
      when(
        () => repository.createAccount(
          fullName: any(named: 'fullName'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          role: any(named: 'role'),
        ),
      ).thenAnswer((_) async => _distributor);
      final cubit = UsersCubit(repository)
        ..emit(const UsersState(status: UsersStatus.ready));

      final created = await cubit.createAccount(
        fullName: 'موزّع تجريبي',
        email: 'distributor@sanad.test',
        password: 'Sanad@2026',
        role: UserRole.distributor,
      );

      expect(created, isTrue);
      expect(cubit.state.accounts, [_distributor]);
      expect(cubit.state.failure, isNull);
    });

    test('refuses an email that is already used', () async {
      when(
        () => repository.createAccount(
          fullName: any(named: 'fullName'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          role: any(named: 'role'),
        ),
      ).thenThrow(const UsersException(UsersFailure.emailExists));
      final cubit = UsersCubit(repository)
        ..emit(const UsersState(status: UsersStatus.ready));

      final created = await cubit.createAccount(
        fullName: 'x',
        email: 'distributor@sanad.test',
        password: 'Sanad@2026',
        role: UserRole.distributor,
      );

      expect(created, isFalse);
      expect(cubit.state.failure, UsersFailure.emailExists);
      expect(cubit.state.accounts, isEmpty);
    });
  });

  blocTest<UsersCubit, UsersState>(
    'changeRole updates the account after the server saves it',
    setUp: () => when(
      () => repository.changeRole(accountId: 'd1', role: UserRole.admin),
    ).thenAnswer((_) async {}),
    build: () => UsersCubit(repository),
    seed: () =>
        const UsersState(status: UsersStatus.ready, accounts: [_distributor]),
    act: (cubit) => cubit.changeRole('d1', UserRole.admin),
    expect: () => [
      const UsersState(
        status: UsersStatus.ready,
        accounts: [_distributor],
        busy: true,
      ),
      UsersState(
        status: UsersStatus.ready,
        accounts: [_distributor.copyWith(role: UserRole.admin)],
      ),
    ],
  );

  blocTest<UsersCubit, UsersState>(
    'setActive(false) deactivates and never deletes the account',
    setUp: () => when(
      () => repository.setActive(accountId: 'd1', active: false),
    ).thenAnswer((_) async {}),
    build: () => UsersCubit(repository),
    seed: () =>
        const UsersState(status: UsersStatus.ready, accounts: [_distributor]),
    act: (cubit) => cubit.setActive('d1', active: false),
    skip: 1,
    expect: () => [
      UsersState(
        status: UsersStatus.ready,
        accounts: [_distributor.copyWith(isActive: false)],
      ),
    ],
  );

  blocTest<UsersCubit, UsersState>(
    'keeps the account unchanged when the server refuses',
    setUp: () => when(
      () => repository.setActive(accountId: 'd1', active: false),
    ).thenThrow(const UsersException(UsersFailure.notAllowed)),
    build: () => UsersCubit(repository),
    seed: () =>
        const UsersState(status: UsersStatus.ready, accounts: [_distributor]),
    act: (cubit) => cubit.setActive('d1', active: false),
    skip: 1,
    expect: () => [
      const UsersState(
        status: UsersStatus.ready,
        accounts: [_distributor],
        failure: UsersFailure.notAllowed,
      ),
    ],
  );
}
