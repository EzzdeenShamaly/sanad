import 'package:equatable/equatable.dart';

import '../data/family_repository.dart';
import '../domain/family.dart';
import '../domain/family_member.dart';

/// Loading until [family] or [failure] is set.
class FamilyDetailsState extends Equatable {
  const FamilyDetailsState({
    this.family,
    this.members = const [],
    this.failure,
  });

  final Family? family;
  final List<FamilyMember> members;
  final FamilyFailure? failure;

  @override
  List<Object?> get props => [family, members, failure];
}
