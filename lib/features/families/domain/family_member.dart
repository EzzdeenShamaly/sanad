import 'package:equatable/equatable.dart';

enum Gender {
  male('male', 'ذكر'),
  female('female', 'أنثى');

  const Gender(this.value, this.label);

  /// The value saved in the database.
  final String value;

  /// The Arabic name shown in the app.
  final String label;
}

/// The special needs the administrator ticks. "Infant" is not one of them: the
/// database works it out from the date of birth.
enum SpecialNeed {
  elderly('elderly', 'كبير في السن'),
  disability('disability', 'إعاقة'),
  chronicIllness('chronic_illness', 'مرض مزمن');

  const SpecialNeed(this.value, this.label);

  final String value;
  final String label;
}

/// A member of a family other than its head.
class FamilyMember extends Equatable {
  const FamilyMember({
    required this.id,
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    this.specialNeeds = const {},
    this.isInfant = false,
  });

  final String id;
  final String fullName;
  final DateTime dateOfBirth;
  final Gender gender;
  final Set<SpecialNeed> specialNeeds;

  /// Younger than 2 years.
  final bool isInfant;

  @override
  List<Object?> get props => [
    id,
    fullName,
    dateOfBirth,
    gender,
    specialNeeds,
    isInfant,
  ];
}
