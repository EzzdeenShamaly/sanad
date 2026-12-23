import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/family_repository.dart';
import '../domain/family_member.dart';
import 'family_details_state.dart';

/// One family and its members (US-04). After every saved change the family is
/// read again, because the database works out the size, "Infant" and "Vulnerable".
class FamilyDetailsCubit extends Cubit<FamilyDetailsState> {
  FamilyDetailsCubit(this._repository, this.familyId)
    : super(const FamilyDetailsState()) {
    _subscription = _repository.changes.listen((_) => load());
  }

  final FamilyRepository _repository;
  final String familyId;
  late final StreamSubscription<void> _subscription;
  int _lastRequest = 0;

  Future<void> load() async {
    final request = ++_lastRequest;
    if (state.failure != null) emit(const FamilyDetailsState());
    FamilyDetailsState next;
    try {
      final (family, members) = await (
        _repository.fetchFamily(familyId),
        _repository.fetchMembers(familyId),
      ).wait;
      next = FamilyDetailsState(family: family, members: members);
    } on ParallelWaitError<Object?, (AsyncError?, AsyncError?)> catch (e) {
      final error = (e.errors.$1 ?? e.errors.$2)!.error;
      next = FamilyDetailsState(
        failure: error is FamilyException
            ? error.failure
            : FamilyFailure.network,
      );
    }
    // A newer request has started: its answer is the right one.
    if (isClosed || request != _lastRequest) return;
    emit(next);
  }

  /// Returns null when the member was saved, otherwise why it was not.
  Future<FamilyFailure?> addMember({
    required String fullName,
    required DateTime dateOfBirth,
    required Gender gender,
    required Set<SpecialNeed> specialNeeds,
  }) async {
    try {
      await _repository.addMember(
        familyId: familyId,
        fullName: fullName.trim(),
        dateOfBirth: dateOfBirth,
        gender: gender,
        specialNeeds: specialNeeds,
      );
    } on FamilyException catch (e) {
      return e.failure;
    }
    return null;
  }

  /// Returns null when the member is gone, otherwise why it is not.
  Future<FamilyFailure?> removeMember(String memberId) async {
    try {
      await _repository.removeMember(memberId);
    } on FamilyException catch (e) {
      // Already removed, for example from another device: only refresh.
      if (e.failure != FamilyFailure.notFound) return e.failure;
      await load();
    }
    return null;
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
