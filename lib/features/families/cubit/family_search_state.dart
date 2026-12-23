import 'package:equatable/equatable.dart';

import '../data/family_repository.dart';
import '../domain/family_match.dart';

enum FamilySearchStatus {
  /// Fewer than 3 characters were typed.
  waiting,
  searching,
  done,
  failed,
}

class FamilySearchState extends Equatable {
  const FamilySearchState({
    this.status = FamilySearchStatus.waiting,
    this.matches = const [],
    this.failure,
  });

  final FamilySearchStatus status;
  final List<FamilyMatch> matches;
  final FamilyFailure? failure;

  @override
  List<Object?> get props => [status, matches, failure];
}
