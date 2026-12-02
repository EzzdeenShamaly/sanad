import 'package:equatable/equatable.dart';

import 'user_role.dart';

/// The signed-in user with the role from the `profiles` table.
class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.isActive = true,
  });

  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final bool isActive;

  @override
  List<Object?> get props => [id, email, fullName, role, isActive];
}
