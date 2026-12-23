/// Why a family could not be saved.
enum FamilyFailure {
  /// "This ID number is already registered to [family head name]".
  duplicateIdNumber,

  /// The signed-in user is not an active administrator.
  notAllowed,

  /// No connection or an unexpected server error.
  network,
}

class FamilyException implements Exception {
  const FamilyException(this.failure, {this.registeredTo});

  final FamilyFailure failure;

  /// The head of the family that already holds the ID number.
  final String? registeredTo;

  @override
  String toString() => 'FamilyException($failure)';
}

/// The camp registry (US-03).
abstract class FamilyRepository {
  /// Registers a family and returns its id. Throws [FamilyException].
  Future<String> registerFamily({
    required String headName,
    required String idNumber,
    required String phone,
  });
}
