import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/family_repository.dart';
import '../domain/id_number.dart';
import 'family_search_state.dart';

/// Searches while the distributor types (US-05).
class FamilySearchCubit extends Cubit<FamilySearchState> {
  FamilySearchCubit(this._repository) : super(const FamilySearchState());

  static const minLength = 3;
  static const typingPause = Duration(milliseconds: 400);

  final FamilyRepository _repository;
  Timer? _timer;
  int _lastRequest = 0;

  /// Waits for a short pause in typing, so not every letter is a request.
  void queryChanged(String text) {
    _timer?.cancel();
    _lastRequest++; // The answer to the previous text is no longer wanted.
    if (normalizeDigits(text).length < minLength) {
      emit(const FamilySearchState());
      return;
    }
    emit(const FamilySearchState(status: FamilySearchStatus.searching));
    _timer = Timer(typingPause, () => search(text));
  }

  Future<void> search(String text) async {
    _timer?.cancel();
    final query = normalizeDigits(text);
    if (query.length < minLength) return;
    final request = ++_lastRequest;
    emit(const FamilySearchState(status: FamilySearchStatus.searching));
    FamilySearchState next;
    try {
      next = FamilySearchState(
        status: FamilySearchStatus.done,
        matches: await _repository.searchFamilies(query),
      );
    } on FamilyException catch (e) {
      next = FamilySearchState(
        status: FamilySearchStatus.failed,
        failure: e.failure,
      );
    }
    if (isClosed || request != _lastRequest) return;
    emit(next);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
