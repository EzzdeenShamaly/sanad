import 'package:equatable/equatable.dart';

import '../data/family_repository.dart';

enum FamilyFormStatus { editing, saving, saved }

class FamilyFormState extends Equatable {
  const FamilyFormState({
    this.status = FamilyFormStatus.editing,
    this.failure,
    this.registeredTo,
  });

  final FamilyFormStatus status;

  /// Why the last save was refused.
  final FamilyFailure? failure;

  /// The head of the family that already holds the ID number.
  final String? registeredTo;

  bool get isSaving => status == FamilyFormStatus.saving;

  @override
  List<Object?> get props => [status, failure, registeredTo];
}
