/// The three roles of Sanad. The value is stored in `profiles.role`.
enum UserRole {
  admin('admin', 'مدير المخيم', '/admin'),
  distributor('distributor', 'موزّع المساعدات', '/distribution'),
  familyHead('family_head', 'رب الأسرة', '/family');

  const UserRole(this.value, this.label, this.homePath);

  /// The value saved in the database.
  final String value;

  /// The Arabic name shown in the app.
  final String label;

  /// The first page this role sees after signing in.
  final String homePath;

  static UserRole? fromValue(String? value) {
    for (final role in UserRole.values) {
      if (role.value == value) return role;
    }
    return null;
  }
}
