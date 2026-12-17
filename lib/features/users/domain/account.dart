import 'package:equatable/equatable.dart';

import '../../auth/domain/user_role.dart';

/// A Sanad account as the administrator sees it on the Users page.
class Account extends Equatable {
  const Account({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.isActive,
  });

  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final bool isActive;

  Account copyWith({UserRole? role, bool? isActive}) => Account(
    id: id,
    email: email,
    fullName: fullName,
    role: role ?? this.role,
    isActive: isActive ?? this.isActive,
  );

  @override
  List<Object?> get props => [id, email, fullName, role, isActive];
}
