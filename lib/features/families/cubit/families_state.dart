import 'package:equatable/equatable.dart';

import '../data/family_repository.dart';
import '../domain/family.dart';

class FamiliesState extends Equatable {
  const FamiliesState({
    this.isLoading = true,
    this.families = const [],
    this.hasMore = false,
    this.failure,
  });

  final bool isLoading;
  final List<Family> families;

  /// There are older families that are not in the list yet.
  final bool hasMore;

  final FamilyFailure? failure;

  @override
  List<Object?> get props => [isLoading, families, hasMore, failure];
}
