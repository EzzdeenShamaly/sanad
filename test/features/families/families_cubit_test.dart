import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanad/features/families/cubit/families_cubit.dart';
import 'package:sanad/features/families/cubit/families_state.dart';
import 'package:sanad/features/families/data/family_repository.dart';
import 'package:sanad/features/families/domain/family.dart';

class _MockFamilyRepository extends Mock implements FamilyRepository {}

Family _family(int i) => Family(
  id: 'f$i',
  headName: 'أسرة $i',
  idNumber: '${900000000 + i}',
  phone: '0590000000',
  size: 1,
  isVulnerable: false,
);

void main() {
  late _MockFamilyRepository repository;
  late StreamController<void> changes;
  late List<Family> saved;

  setUp(() {
    repository = _MockFamilyRepository();
    changes = StreamController<void>.broadcast();
    addTearDown(changes.close);
    saved = [_family(1)];
    when(() => repository.changes).thenAnswer((_) => changes.stream);
    when(() => repository.fetchFamilies(limit: any(named: 'limit'))).thenAnswer(
      (call) async => saved.take(call.namedArguments[#limit] as int).toList(),
    );
  });

  FamiliesCubit build() {
    final cubit = FamiliesCubit(repository);
    addTearDown(cubit.close);
    return cubit;
  }

  test('loads the families', () async {
    final cubit = build();
    await cubit.load();
    expect(
      cubit.state,
      FamiliesState(isLoading: false, families: [_family(1)]),
    );
  });

  test('refreshes after a change is saved', () async {
    final cubit = build();
    await cubit.load();
    saved = [_family(2), _family(1)];
    changes.add(null);
    await pumpEventQueue();
    expect(cubit.state.families, saved);
  });

  test('shows 50 families at a time', () async {
    saved = [for (var i = 0; i < 60; i++) _family(i)];
    final cubit = build();
    await cubit.load();
    expect(cubit.state.families, hasLength(50));
    expect(cubit.state.hasMore, isTrue);

    await cubit.loadMore();
    expect(cubit.state.families, hasLength(60));
    expect(cubit.state.hasMore, isFalse);
  });

  test('a slow old answer does not replace a newer one', () async {
    final slow = Completer<List<Family>>();
    when(
      () => repository.fetchFamilies(limit: any(named: 'limit')),
    ).thenAnswer((_) => slow.future);
    final cubit = build();
    final first = cubit.load();
    when(
      () => repository.fetchFamilies(limit: any(named: 'limit')),
    ).thenAnswer((_) async => [_family(2)]);
    await cubit.load();
    slow.complete([_family(1)]);
    await first;
    expect(cubit.state.families, [_family(2)]);
  });

  test('reports a failed load', () async {
    when(
      () => repository.fetchFamilies(limit: any(named: 'limit')),
    ).thenThrow(const FamilyException(FamilyFailure.network));
    final cubit = build();
    await cubit.load();
    expect(cubit.state.failure, FamilyFailure.network);
  });
}
