import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanad/features/families/cubit/family_details_cubit.dart';
import 'package:sanad/features/families/cubit/family_details_state.dart';
import 'package:sanad/features/families/data/family_repository.dart';
import 'package:sanad/features/families/data/supabase_family_repository.dart';
import 'package:sanad/features/families/domain/family.dart';
import 'package:sanad/features/families/domain/family_member.dart';

class _MockFamilyRepository extends Mock implements FamilyRepository {}

Family _family({int size = 1, bool isVulnerable = false}) => Family(
  id: 'f1',
  headName: 'أسرة تجريبية',
  idNumber: '900000001',
  phone: '0590000001',
  size: size,
  isVulnerable: isVulnerable,
);

final _birth = DateTime(1990);
final _member = FamilyMember(
  id: 'm1',
  fullName: 'فرد',
  dateOfBirth: _birth,
  gender: Gender.female,
  specialNeeds: const {SpecialNeed.disability},
);

void main() {
  late _MockFamilyRepository repository;
  late FamilyDetailsCubit cubit;
  late StreamController<void> changes;

  void serve(Family family, List<FamilyMember> members) {
    when(() => repository.fetchFamily('f1')).thenAnswer((_) async => family);
    when(() => repository.fetchMembers('f1')).thenAnswer((_) async => members);
  }

  When<Future<void>> whenAdd() => when(
    () => repository.addMember(
      familyId: 'f1',
      fullName: 'فرد',
      dateOfBirth: _birth,
      gender: Gender.female,
      specialNeeds: {SpecialNeed.disability},
    ),
  );

  Future<FamilyFailure?> add() => cubit.addMember(
    fullName: ' فرد ',
    dateOfBirth: _birth,
    gender: Gender.female,
    specialNeeds: {SpecialNeed.disability},
  );

  setUp(() {
    repository = _MockFamilyRepository();
    changes = StreamController<void>.broadcast();
    addTearDown(changes.close);
    when(() => repository.changes).thenAnswer((_) => changes.stream);
    cubit = FamilyDetailsCubit(repository, 'f1');
    addTearDown(cubit.close);
    serve(_family(), []);
  });

  test('adding a member shows it with the new size and badge', () async {
    await cubit.load();
    whenAdd().thenAnswer((_) async {
      serve(_family(size: 2, isVulnerable: true), [_member]);
      changes.add(null);
    });

    expect(await add(), isNull);
    await pumpEventQueue();
    expect(
      cubit.state,
      FamilyDetailsState(
        family: _family(size: 2, isVulnerable: true),
        members: [_member],
      ),
    );
  });

  test('a refused member leaves the page as it was', () async {
    await cubit.load();
    whenAdd().thenThrow(const FamilyException(FamilyFailure.network));

    expect(await add(), FamilyFailure.network);
    expect(cubit.state, FamilyDetailsState(family: _family()));
  });

  test('removing a member updates the size', () async {
    serve(_family(size: 2), [_member]);
    await cubit.load();
    when(() => repository.removeMember('m1')).thenAnswer((_) async {
      serve(_family(), []);
      changes.add(null);
    });

    expect(await cubit.removeMember('m1'), isNull);
    await pumpEventQueue();
    expect(cubit.state, FamilyDetailsState(family: _family()));
  });

  test('a member that is already gone only refreshes the page', () async {
    serve(_family(size: 2), [_member]);
    await cubit.load();
    when(() => repository.removeMember('m1')).thenAnswer((_) async {
      serve(_family(), []);
      throw const FamilyException(FamilyFailure.notFound);
    });

    expect(await cubit.removeMember('m1'), isNull);
    await pumpEventQueue();
    expect(cubit.state.members, isEmpty);
  });

  test('reports an unknown family, and loads again on retry', () async {
    when(() => repository.fetchFamily('f1')).thenAnswer(
      (_) async => throw const FamilyException(FamilyFailure.notFound),
    );
    await cubit.load();
    expect(
      cubit.state,
      const FamilyDetailsState(failure: FamilyFailure.notFound),
    );

    serve(_family(), []);
    await cubit.load();
    expect(cubit.state, FamilyDetailsState(family: _family()));
  });

  test('reads the database rows', () {
    expect(
      familyFromRow(const {
        'id': 'f1',
        'head_name': 'أسرة تجريبية',
        'id_number': '900000001',
        'phone': '0590000001',
        'head_special_needs': <String>[],
        'family_size': 2,
        'is_vulnerable': true,
      }),
      _family(size: 2, isVulnerable: true),
    );
    expect(
      familyMemberFromRow(const {
        'id': 'm1',
        'full_name': 'فرد',
        'date_of_birth': '1990-01-01',
        'gender': 'female',
        'special_needs': ['disability'],
        'is_infant': false,
      }),
      _member,
    );
  });
}
