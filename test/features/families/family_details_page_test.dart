import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanad/app.dart';
import 'package:sanad/core/strings.dart';
import 'package:sanad/features/auth/data/auth_repository.dart';
import 'package:sanad/features/auth/domain/app_user.dart';
import 'package:sanad/features/auth/domain/user_role.dart';
import 'package:sanad/features/families/data/family_repository.dart';
import 'package:sanad/features/families/domain/family.dart';
import 'package:sanad/features/families/domain/family_member.dart';

class _MockFamilyRepository extends Mock implements FamilyRepository {}

class _MockAuthRepository extends Mock implements AuthRepository {}

Family _family({int size = 1, bool isVulnerable = false}) => Family(
  id: 'f1',
  headName: 'أسرة تجريبية',
  idNumber: '900000001',
  phone: '0590000001',
  size: size,
  isVulnerable: isVulnerable,
);

final _infant = FamilyMember(
  id: 'm1',
  fullName: 'فرد',
  dateOfBirth: DateTime(2026, 6),
  gender: Gender.male,
  specialNeeds: const {SpecialNeed.disability},
  isInfant: true,
);

void main() {
  setUpAll(() {
    registerFallbackValue(DateTime(2000));
    registerFallbackValue(Gender.male);
    registerFallbackValue(<SpecialNeed>{});
  });

  late _MockFamilyRepository repository;
  late StreamController<void> changes;

  void serve(Family family, List<FamilyMember> members) {
    when(
      () => repository.fetchFamilies(limit: any(named: 'limit')),
    ).thenAnswer((_) async => [family]);
    when(() => repository.fetchFamily('f1')).thenAnswer((_) async => family);
    when(() => repository.fetchMembers('f1')).thenAnswer((_) async => members);
  }

  Future<void> add() => repository.addMember(
    familyId: any(named: 'familyId'),
    fullName: any(named: 'fullName'),
    dateOfBirth: any(named: 'dateOfBirth'),
    gender: any(named: 'gender'),
    specialNeeds: any(named: 'specialNeeds'),
  );

  setUp(() {
    repository = _MockFamilyRepository();
    changes = StreamController<void>.broadcast();
    addTearDown(changes.close);
    when(() => repository.changes).thenAnswer((_) => changes.stream);
  });

  /// Signs in as the administrator and opens the registry.
  Future<void> openRegistry(WidgetTester tester) async {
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
  }

  Future<void> openFamily(WidgetTester tester) async {
    await openRegistry(tester);
    await tester.tap(find.byKey(const Key('families.tile.900000001')));
    await tester.pumpAndSettle();
  }

  testWidgets('the registry marks a vulnerable family', (tester) async {
    serve(_family(size: 2, isVulnerable: true), [_infant]);
    await openRegistry(tester);
    expect(find.text(AppStrings.vulnerable), findsOneWidget);
  });

  testWidgets('the registry has no badge for other families', (tester) async {
    serve(_family(), []);
    await openRegistry(tester);
    expect(find.text('أسرة تجريبية'), findsOneWidget);
    expect(find.text(AppStrings.vulnerable), findsNothing);
  });

  testWidgets('adds a member with a special need', (tester) async {
    serve(_family(), []);
    when(add).thenAnswer((_) async {
      serve(_family(size: 2, isVulnerable: true), [_infant]);
      changes.add(null);
    });
    await openFamily(tester);
    expect(find.text(AppStrings.noMembers), findsOneWidget);

    await tester.tap(find.byKey(const Key('family.addMember')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('member.name')), 'فرد');
    await tester.tap(find.byKey(const Key('member.dateOfBirth')));
    await tester.pumpAndSettle();
    final picker = tester.element(find.byType(DatePickerDialog));
    await tester.tap(find.text(MaterialLocalizations.of(picker).okButtonLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('member.gender')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Gender.male.label).last);
    await tester.pumpAndSettle();
    final need = find.byKey(const Key('need.disability'));
    await tester.ensureVisible(need);
    await tester.tap(need);
    await tester.tap(find.byKey(const Key('member.save')));
    await tester.pumpAndSettle();

    verify(
      () => repository.addMember(
        familyId: 'f1',
        fullName: 'فرد',
        dateOfBirth: DateUtils.dateOnly(DateTime.now()),
        gender: Gender.male,
        specialNeeds: {SpecialNeed.disability},
      ),
    ).called(1);
    expect(find.byKey(const Key('member.save')), findsNothing);
    expect(find.text('فرد'), findsOneWidget);
    expect(find.text('${AppStrings.familySize}: 2'), findsOneWidget);
    expect(find.textContaining(AppStrings.infant), findsOneWidget);
    expect(find.text(AppStrings.vulnerable), findsOneWidget);
  });

  testWidgets('shows the special needs of the head', (tester) async {
    serve(
      const Family(
        id: 'f1',
        headName: 'أسرة تجريبية',
        idNumber: '900000001',
        phone: '0590000001',
        size: 1,
        isVulnerable: true,
        headNeeds: {SpecialNeed.elderly},
      ),
      [],
    );
    await openFamily(tester);
    expect(find.textContaining(SpecialNeed.elderly.label), findsOneWidget);
  });

  testWidgets('name, date of birth and gender are required', (tester) async {
    serve(_family(), []);
    await openFamily(tester);
    await tester.tap(find.byKey(const Key('family.addMember')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('member.save')));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.fieldRequired), findsNWidgets(3));
    verifyNever(add);
  });

  testWidgets('removes a member only after confirming', (tester) async {
    serve(_family(size: 2), [_infant]);
    when(() => repository.removeMember('m1')).thenAnswer((_) async {
      serve(_family(), []);
      changes.add(null);
    });
    await openFamily(tester);

    await tester.tap(find.byKey(const Key('member.remove.m1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.cancel));
    await tester.pumpAndSettle();
    verifyNever(() => repository.removeMember('m1'));

    await tester.tap(find.byKey(const Key('member.remove.m1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('member.confirmRemove')));
    await tester.pumpAndSettle();
    expect(find.text('فرد'), findsNothing);
    expect(find.text('${AppStrings.familySize}: 1'), findsOneWidget);
  });

  group('edit', () {
    const edited = Family(
      id: 'f1',
      headName: 'أسرة تجريبية',
      idNumber: '900000001',
      phone: '0599999999',
      size: 1,
      isVulnerable: false,
    );

    Future<void> update() => repository.updateFamily(
      familyId: any(named: 'familyId'),
      headName: any(named: 'headName'),
      idNumber: any(named: 'idNumber'),
      phone: any(named: 'phone'),
      headNeeds: any(named: 'headNeeds'),
    );

    Future<void> openEdit(WidgetTester tester) async {
      serve(_family(), []);
      await openFamily(tester);
      await tester.tap(find.byKey(const Key('family.edit')));
      await tester.pumpAndSettle();
    }

    testWidgets('the family page shows the new phone number', (tester) async {
      when(update).thenAnswer((_) async {
        serve(edited, []);
        changes.add(null);
      });
      await openEdit(tester);
      expect(find.text('0590000001'), findsOneWidget); // the saved record
      await tester.enterText(
        find.byKey(const Key('family.phone')),
        '0599999999',
      );
      await tester.tap(find.byKey(const Key('family.save')));
      await tester.pumpAndSettle();

      verify(
        () => repository.updateFamily(
          familyId: 'f1',
          headName: 'أسرة تجريبية',
          idNumber: '900000001',
          phone: '0599999999',
          headNeeds: {},
        ),
      ).called(1);
      expect(find.byKey(const Key('family.save')), findsNothing);
      expect(find.textContaining('0599999999'), findsOneWidget);
      expect(find.text(AppStrings.familyUpdated), findsOneWidget);
    });

    testWidgets('refuses the ID number of another family', (tester) async {
      when(update).thenThrow(
        const FamilyException(
          FamilyFailure.duplicateIdNumber,
          registeredTo: 'أسرة ثانية',
        ),
      );
      await openEdit(tester);
      await tester.enterText(
        find.byKey(const Key('family.idNumber')),
        '900000002',
      );
      await tester.tap(find.byKey(const Key('family.save')));
      await tester.pumpAndSettle();

      expect(
        find.text(AppStrings.idNumberUsedBy('أسرة ثانية')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('family.save')), findsOneWidget);
    });
  });
}
