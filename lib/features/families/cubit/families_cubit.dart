import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/family_repository.dart';
import 'families_state.dart';

/// The registry list. It refreshes itself after every saved change.
class FamiliesCubit extends Cubit<FamiliesState> {
  FamiliesCubit(this._repository) : super(const FamiliesState()) {
    _subscription = _repository.changes.listen((_) => load());
  }

  static const pageSize = 50;

  final FamilyRepository _repository;
  late final StreamSubscription<void> _subscription;
  int _limit = pageSize;
  int _lastRequest = 0;

  Future<void> load() async {
    final request = ++_lastRequest;
    emit(FamiliesState(families: state.families, hasMore: state.hasMore));
    FamiliesState next;
    try {
      // One more than the page tells whether there are older families.
      final rows = await _repository.fetchFamilies(limit: _limit + 1);
      next = FamiliesState(
        isLoading: false,
        families: rows.take(_limit).toList(),
        hasMore: rows.length > _limit,
      );
    } on FamilyException catch (e) {
      next = FamiliesState(isLoading: false, failure: e.failure);
    }
    // A newer request has started: its answer is the right one.
    if (isClosed || request != _lastRequest) return;
    emit(next);
  }

  Future<void> loadMore() {
    _limit += pageSize;
    return load();
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
