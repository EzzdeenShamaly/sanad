import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanad/features/families/cubit/family_form_cubit.dart';
import 'package:sanad/features/families/cubit/family_form_state.dart';
import 'package:sanad/features/families/data/family_repository.dart';
import 'package:sanad/features/families/data/supabase_family_repository.dart';
import 'package:sanad/features/families/domain/family_member.dart';
import 'package:sanad/features/families/domain/id_number.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

class _MockFamilyRepository extends Mock implements FamilyRepository {}

const _saving = FamilyFormState(status: FamilyFormStatus.saving);

void main() {
  setUpAll(() => registerFallbackValue(<SpecialNeed>{}));

  late _MockFamilyRepository repository;
  setUp(() => repository = _MockFamilyRepository());

  When<Future<String>> whenRegister() => when(
    () => repository.registerFamily(
      headName: any(named: 'headName'),
      idNumber: any(named: 'idNumber'),
      phone: any(named: 'phone'),
      headNeeds: any(named: 'headNeeds'),
    ),
  );

  Future<void> save(FamilyFormCubit cubit) => cubit.save(
    headName: ' أسرة تجريبية ',
    idNumber: '٩٠٠٠٠٠٠٠١',
    phone: ' ٠٥٩٠٠٠٠٠٠١',
    headNeeds: {SpecialNeed.elderly},
  );

  blocTest<FamilyFormCubit, FamilyFormState>(
    'saves the family with trimmed text and 0-9 digits',
    setUp: () => whenRegister().thenAnswer((_) async => 'f1'),
    build: () => FamilyFormCubit(repository),
    act: save,
    expect: () => [
      _saving,
      const FamilyFormState(status: FamilyFormStatus.saved),
    ],
    verify: (_) => verify(
      () => repository.registerFamily(
        headName: 'أسرة تجريبية',
        idNumber: '900000001',
        phone: '0590000001',
        headNeeds: {SpecialNeed.elderly},
      ),
    ).called(1),
  );

  blocTest<FamilyFormCubit, FamilyFormState>(
    'a used ID number keeps the name of the registered family head',
    setUp: () => whenRegister().thenThrow(
      const FamilyException(
        FamilyFailure.duplicateIdNumber,
        registeredTo: 'أسرة سابقة',
      ),
    ),
    build: () => FamilyFormCubit(repository),
    act: (cubit) async {
      await save(cubit);
      cubit.idNumberChanged();
    },
    expect: () => [
      _saving,
      const FamilyFormState(
        failure: FamilyFailure.duplicateIdNumber,
        registeredTo: 'أسرة سابقة',
      ),
      const FamilyFormState(),
    ],
  );

  test('an edited family is updated, not registered again', () async {
    when(
      () => repository.updateFamily(
        familyId: any(named: 'familyId'),
        headName: any(named: 'headName'),
        idNumber: any(named: 'idNumber'),
        phone: any(named: 'phone'),
        headNeeds: any(named: 'headNeeds'),
      ),
    ).thenAnswer((_) async {});
    final cubit = FamilyFormCubit(repository, familyId: 'f1');
    addTearDown(cubit.close);
    await save(cubit);

    expect(cubit.state.status, FamilyFormStatus.saved);
    verify(
      () => repository.updateFamily(
        familyId: 'f1',
        headName: 'أسرة تجريبية',
        idNumber: '900000001',
        phone: '0590000001',
        headNeeds: {SpecialNeed.elderly},
      ),
    ).called(1);
    verifyNever(
      () => repository.registerFamily(
        headName: any(named: 'headName'),
        idNumber: any(named: 'idNumber'),
        phone: any(named: 'phone'),
        headNeeds: any(named: 'headNeeds'),
      ),
    );
  });

  blocTest<FamilyFormCubit, FamilyFormState>(
    'pressing save twice registers the family once',
    setUp: () => whenRegister().thenAnswer((_) async => 'f1'),
    build: () => FamilyFormCubit(repository),
    act: (cubit) => Future.wait([save(cubit), save(cubit)]),
    verify: (_) => verify(
      () => repository.registerFamily(
        headName: any(named: 'headName'),
        idNumber: any(named: 'idNumber'),
        phone: any(named: 'phone'),
        headNeeds: any(named: 'headNeeds'),
      ),
    ).called(1),
  );

  test('an ID number is exactly 9 digits, in Arabic or Latin digits', () {
    expect(isValidIdNumber('900000001'), isTrue);
    expect(isValidIdNumber('٩٠٠٠٠٠٠٠١'), isTrue);
    expect(isValidIdNumber('۹۰۰۰۰۰۰۰۱'), isTrue);
    expect(isValidIdNumber('90000000'), isFalse);
    expect(isValidIdNumber('9000000011'), isFalse);
    expect(isValidIdNumber('90000000a'), isFalse);
  });

  test('database errors become family failures', () {
    final duplicate = familyExceptionFrom(
      const PostgrestException(message: '', code: '23505', details: 'أسرة'),
    );
    expect(duplicate.failure, FamilyFailure.duplicateIdNumber);
    expect(duplicate.registeredTo, 'أسرة');
    expect(
      familyExceptionFrom(
        const PostgrestException(message: '', code: '42501'),
      ).failure,
      FamilyFailure.notAllowed,
    );
    expect(
      familyExceptionFrom(const PostgrestException(message: '')).failure,
      FamilyFailure.network,
    );
  });
}
