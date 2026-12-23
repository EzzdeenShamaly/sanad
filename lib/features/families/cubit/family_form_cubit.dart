import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/family_repository.dart';
import '../domain/family_member.dart';
import '../domain/id_number.dart';
import 'family_form_state.dart';

/// Saves the family form: a new family (US-03), or the record of [familyId]
/// (US-13).
class FamilyFormCubit extends Cubit<FamilyFormState> {
  FamilyFormCubit(this._repository, {this.familyId})
    : super(const FamilyFormState());

  final FamilyRepository _repository;

  /// The family being edited, or null for a new one.
  final String? familyId;

  Future<void> save({
    required String headName,
    required String idNumber,
    required String phone,
    required Set<SpecialNeed> headNeeds,
  }) async {
    if (state.isSaving) return;
    emit(const FamilyFormState(status: FamilyFormStatus.saving));
    try {
      final id = familyId;
      if (id == null) {
        await _repository.registerFamily(
          headName: headName.trim(),
          idNumber: normalizeDigits(idNumber),
          phone: normalizeDigits(phone),
          headNeeds: headNeeds,
        );
      } else {
        await _repository.updateFamily(
          familyId: id,
          headName: headName.trim(),
          idNumber: normalizeDigits(idNumber),
          phone: normalizeDigits(phone),
          headNeeds: headNeeds,
        );
      }
      if (isClosed) return;
      emit(const FamilyFormState(status: FamilyFormStatus.saved));
    } on FamilyException catch (e) {
      if (isClosed) return;
      emit(FamilyFormState(failure: e.failure, registeredTo: e.registeredTo));
    }
  }

  /// The ID number was changed, so the duplicate message no longer applies.
  void idNumberChanged() {
    if (state.failure == FamilyFailure.duplicateIdNumber) {
      emit(const FamilyFormState());
    }
  }
}
