import 'package:equatable/equatable.dart';

import 'family_member.dart';

/// A family as it appears in the registry.
class Family extends Equatable {
  const Family({
    required this.id,
    required this.headName,
    required this.idNumber,
    required this.phone,
    required this.size,
    required this.isVulnerable,
    this.headNeeds = const {},
  });

  final String id;
  final String headName;
  final String idNumber;
  final String phone;

  /// The head and the members.
  final int size;

  /// The head or a member has a special need, or a member is an infant.
  final bool isVulnerable;

  /// The special needs of the head.
  final Set<SpecialNeed> headNeeds;

  @override
  List<Object?> get props => [
    id,
    headName,
    idNumber,
    phone,
    size,
    isVulnerable,
    headNeeds,
  ];
}
