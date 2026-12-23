import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/family_repository.dart';
import '../domain/family_member.dart';
import '../domain/id_number.dart';
import 'family_form_state.dart';

/// Saves the "New family" form (US-03).
class FamilyFormCubit extends Cubit<FamilyFormState> {
  FamilyFormCubit(this._repository) : super(const FamilyFormState());

  final FamilyRepository _repository;

  Future<void> save({
    required String headName,
    required String idNumber,
    required String phone,
    required Set<SpecialNeed> headNeeds,
  }) async {
    if (state.isSaving) return;
    emit(const FamilyFormState(status: FamilyFormStatus.saving));
    try {
      await _repository.registerFamily(
        headName: headName.trim(),
        idNumber: normalizeDigits(idNumber),
        phone: normalizeDigits(phone),
        headNeeds: headNeeds,
      );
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
