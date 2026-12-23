import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanad/app.dart';
import 'package:sanad/core/strings.dart';
import 'package:sanad/features/auth/data/auth_repository.dart';
import 'package:sanad/features/auth/domain/app_user.dart';
import 'package:sanad/features/auth/domain/user_role.dart';
import 'package:sanad/features/families/cubit/family_form_cubit.dart';
import 'package:sanad/features/families/data/family_repository.dart';
import 'package:sanad/features/families/domain/family_member.dart';
import 'package:sanad/features/families/presentation/family_form_page.dart';

class _MockFamilyRepository extends Mock implements FamilyRepository {}

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  setUpAll(() => registerFallbackValue(<SpecialNeed>{}));

  late _MockFamilyRepository repository;
  setUp(() => repository = _MockFamilyRepository());

  Future<String> register() => repository.registerFamily(
    headName: any(named: 'headName'),
    idNumber: any(named: 'idNumber'),
    phone: any(named: 'phone'),
    headNeeds: any(named: 'headNeeds'),
  );

  Future<void> open(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: BlocProvider(
        create: (_) => FamilyFormCubit(repository),
        child: const FamilyFormPage(),
      ),
    ),
  );

  Future<void> fillAndSave(
    WidgetTester tester, {
    String idNumber = '900000001',
  }) async {
    await tester.enterText(find.byKey(const Key('family.headName')), 'أسرة');
    await tester.enterText(find.byKey(const Key('family.idNumber')), idNumber);
    await tester.enterText(find.byKey(const Key('family.phone')), '0590000001');
    await tester.tap(find.byKey(const Key('family.save')));
    await tester.pumpAndSettle();
  }

  testWidgets('saves the family and shows the success message', (tester) async {
    when(register).thenAnswer((_) async => 'f1');
    await open(tester);
    await fillAndSave(tester);

    expect(find.text(AppStrings.familyRegistered), findsOneWidget);
    expect(find.text('900000001'), findsNothing); // ready for the next family
    verify(register).called(1);
  });

  testWidgets('saves the special needs of the head, then unticks them', (
    tester,
  ) async {
    when(register).thenAnswer((_) async => 'f1');
    await open(tester);
    final elderly = find.byKey(const Key('need.elderly'));
    await tester.tap(elderly);
    await tester.pump();
    expect(tester.widget<CheckboxListTile>(elderly).value, isTrue);
    await fillAndSave(tester);

    verify(
      () => repository.registerFamily(
        headName: 'أسرة',
        idNumber: '900000001',
        phone: '0590000001',
        headNeeds: {SpecialNeed.elderly},
      ),
    ).called(1);
    expect(tester.widget<CheckboxListTile>(elderly).value, isFalse);
  });

  testWidgets('names the family that already holds the ID number', (
    tester,
  ) async {
    when(register).thenThrow(
      const FamilyException(
        FamilyFailure.duplicateIdNumber,
        registeredTo: 'أسرة سابقة',
      ),
    );
    await open(tester);
    await fillAndSave(tester);

    final message = AppStrings.idNumberUsedBy('أسرة سابقة');
    expect(find.text(message), findsOneWidget);
    expect(find.text('900000001'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('family.idNumber')),
      '900000002',
    );
    await tester.pumpAndSettle();
    expect(find.text(message), findsNothing);

    when(register).thenAnswer((_) async => 'f2');
    await tester.tap(find.byKey(const Key('family.save')));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.familyRegistered), findsOneWidget);
  });

  testWidgets('refuses an ID number that is not 9 digits', (tester) async {
    await open(tester);
    await fillAndSave(tester, idNumber: '12345678');

    expect(find.text(AppStrings.idNumberDigits), findsOneWidget);
    verifyNever(register);
  });

  testWidgets('highlights the empty fields and does not save', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('family.save')));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.fieldRequired), findsNWidgets(3));
    verifyNever(register);
  });

  testWidgets('keeps the text when the connection fails', (tester) async {
    when(register).thenThrow(const FamilyException(FamilyFailure.network));
    await open(tester);
    await fillAndSave(tester);

    expect(find.text(AppStrings.networkError), findsOneWidget);
    expect(find.text('900000001'), findsOneWidget);
  });

  testWidgets('the administrator opens the form from the registry', (
    tester,
  ) async {
    when(() => repository.changes).thenAnswer((_) => const Stream.empty());
    when(
      () => repository.fetchFamilies(limit: any(named: 'limit')),
    ).thenAnswer((_) async => []);
    final auth = _MockAuthRepository();
    when(auth.currentUser).thenAnswer(
      (_) async => const AppUser(
        id: 'a1',
        email: 'admin@sanad.test',
        fullName: 'مدير تجريبي',
        role: UserRole.admin,
      ),
    );
    await tester.pumpWidget(
      SanadApp(authRepository: auth, familyRepository: repository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home.families')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('families.new')));
    await tester.pumpAndSettle();

    expect(find.byType(FamilyFormPage), findsOneWidget);
  });
}
