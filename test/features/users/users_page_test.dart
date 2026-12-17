import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanad/core/strings.dart';
import 'package:sanad/features/auth/cubit/auth_cubit.dart';
import 'package:sanad/features/auth/data/auth_repository.dart';
import 'package:sanad/features/auth/domain/user_role.dart';
import 'package:sanad/features/users/cubit/users_cubit.dart';
import 'package:sanad/features/users/data/users_repository.dart';
import 'package:sanad/features/users/domain/account.dart';
import 'package:sanad/features/users/presentation/users_page.dart';

class _MockUsersRepository extends Mock implements UsersRepository {}

class _MockAuthRepository extends Mock implements AuthRepository {}

const _distributor = Account(
  id: 'd1',
  email: 'distributor@sanad.test',
  fullName: 'موزّع تجريبي',
  role: UserRole.distributor,
  isActive: true,
);

Widget _app(UsersRepository repository) => MaterialApp(
  home: BlocProvider(
    create: (_) => AuthCubit(_MockAuthRepository()),
    child: BlocProvider(
      create: (_) => UsersCubit(repository)..load(),
      child: const UsersPage(),
    ),
  ),
);

void main() {
  setUpAll(() => registerFallbackValue(UserRole.admin));

  late _MockUsersRepository repository;
  setUp(() {
    repository = _MockUsersRepository();
    when(repository.fetchAccounts).thenAnswer((_) async => [_distributor]);
  });

  testWidgets('lists the accounts with role and status', (tester) async {
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('موزّع تجريبي'), findsOneWidget);
    expect(find.textContaining(UserRole.distributor.label), findsOneWidget);
    expect(find.textContaining(AppStrings.active), findsOneWidget);
  });

  testWidgets('the create form checks the required fields', (tester) async {
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('users.create')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('createAccount.submit')));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.fieldRequired), findsNWidgets(4));
    verifyNever(
      () => repository.createAccount(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        role: any(named: 'role'),
      ),
    );
  });

  testWidgets('shows "email already exists" and keeps the form open', (
    tester,
  ) async {
    when(
      () => repository.createAccount(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        role: any(named: 'role'),
      ),
    ).thenThrow(const UsersException(UsersFailure.emailExists));

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('users.create')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('createAccount.name')),
      'موزّع',
    );
    await tester.enterText(
      find.byKey(const Key('createAccount.email')),
      'distributor@sanad.test',
    );
    await tester.enterText(
      find.byKey(const Key('createAccount.password')),
      'Sanad@2026',
    );
    await tester.tap(find.byKey(const Key('createAccount.role')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(UserRole.distributor.label).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('createAccount.submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('createAccount.error')), findsOneWidget);
    expect(find.text(AppStrings.emailExists), findsOneWidget);
    expect(find.byType(CreateAccountDialog), findsOneWidget);
  });
}
