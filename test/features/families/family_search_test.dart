import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanad/app.dart';
import 'package:sanad/core/strings.dart';
import 'package:sanad/features/auth/data/auth_repository.dart';
import 'package:sanad/features/auth/domain/app_user.dart';
import 'package:sanad/features/auth/domain/user_role.dart';
import 'package:sanad/features/families/cubit/family_search_cubit.dart';
import 'package:sanad/features/families/cubit/family_search_state.dart';
import 'package:sanad/features/families/data/family_repository.dart';
import 'package:sanad/features/families/data/supabase_family_repository.dart';
import 'package:sanad/features/families/domain/family_match.dart';

class _MockFamilyRepository extends Mock implements FamilyRepository {}

class _MockAuthRepository extends Mock implements AuthRepository {}

const _first = FamilyMatch(
  id: 'f1',
  headName: 'أحمد التجريبي',
  idNumber: '000000001',
  size: 4,
);
const _second = FamilyMatch(
  id: 'f2',
  headName: 'أحمد النموذجي',
  idNumber: '000000002',
  size: 2,
);

void main() {
  late _MockFamilyRepository repository;
  setUp(() {
    repository = _MockFamilyRepository();
    when(() => repository.searchFamilies(any())).thenAnswer((_) async => []);
  });

  test('a slow old answer does not replace a newer one', () async {
    final slow = Completer<List<FamilyMatch>>();
    when(
      () => repository.searchFamilies('أحمد'),
    ).thenAnswer((_) => slow.future);
    when(
      () => repository.searchFamilies('أحمد ن'),
    ).thenAnswer((_) async => [_second]);
    final cubit = FamilySearchCubit(repository);
    addTearDown(cubit.close);

    final old = cubit.search('أحمد');
    await cubit.search('أحمد ن');
    slow.complete([_first, _second]);
    await old;

    expect(
      cubit.state,
      const FamilySearchState(
        status: FamilySearchStatus.done,
        matches: [_second],
      ),
    );
  });

  test('reads the database row', () {
    expect(
      familyMatchFromRow(const {
        'id': 'f1',
        'head_name': 'أحمد التجريبي',
        'id_number': '000000001',
        'family_size': 4,
      }),
      _first,
    );
  });

  group('search screen', () {
    /// Signs in as the distributor and opens the search from the home page.
    Future<void> open(WidgetTester tester) async {
      final auth = _MockAuthRepository();
      when(auth.currentUser).thenAnswer(
        (_) async => const AppUser(
          id: 'd1',
          email: 'distributor@sanad.test',
          fullName: 'موزّع تجريبي',
          role: UserRole.distributor,
        ),
      );
      await tester.pumpWidget(
        SanadApp(authRepository: auth, familyRepository: repository),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('home.searchFamily')));
      await tester.pumpAndSettle();
    }

    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(find.byKey(const Key('search.query')), text);
      await tester.pump(FamilySearchCubit.typingPause);
      await tester.pumpAndSettle();
    }

    testWidgets('a full ID number shows name, tent and family size', (
      tester,
    ) async {
      when(
        () => repository.searchFamilies('000000001'),
      ).thenAnswer((_) async => [_first]);
      await open(tester);
      await type(tester, '٠٠٠٠٠٠٠٠١');

      expect(find.text('أحمد التجريبي'), findsOneWidget);
      expect(find.textContaining(AppStrings.noTentYet), findsOneWidget);
      expect(
        find.textContaining('${AppStrings.familySize}: 4'),
        findsOneWidget,
      );
    });

    testWidgets('part of a name shows every match', (tester) async {
      when(
        () => repository.searchFamilies('أحم'),
      ).thenAnswer((_) async => [_first, _second]);
      await open(tester);
      await type(tester, 'أحم');

      expect(find.text('أحمد التجريبي'), findsOneWidget);
      expect(find.text('أحمد النموذجي'), findsOneWidget);
    });

    testWidgets('says when no family matches', (tester) async {
      await open(tester);
      await type(tester, '999999999');
      expect(find.text(AppStrings.noFamilyFound), findsOneWidget);
    });

    testWidgets('fewer than 3 letters are not searched', (tester) async {
      await open(tester);
      await type(tester, 'أح');
      expect(find.text(AppStrings.searchMinLength), findsOneWidget);
      verifyNever(() => repository.searchFamilies(any()));
    });

    testWidgets('typing quickly sends one request', (tester) async {
      await open(tester);
      final field = find.byKey(const Key('search.query'));
      await tester.enterText(field, 'أحم');
      await tester.pump(const Duration(milliseconds: 100));
      await type(tester, 'أحمد');
      verify(() => repository.searchFamilies(any())).called(1);
    });

    testWidgets('a failed search can be tried again', (tester) async {
      when(
        () => repository.searchFamilies(any()),
      ).thenThrow(const FamilyException(FamilyFailure.network));
      await open(tester);
      await type(tester, 'أحمد');
      expect(find.text(AppStrings.networkError), findsOneWidget);

      when(
        () => repository.searchFamilies(any()),
      ).thenAnswer((_) async => [_first]);
      await tester.tap(find.text(AppStrings.retry));
      await tester.pumpAndSettle();
      expect(find.text('أحمد التجريبي'), findsOneWidget);
    });
  });
}
