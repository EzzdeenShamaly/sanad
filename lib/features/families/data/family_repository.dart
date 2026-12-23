import '../domain/family.dart';
import '../domain/family_match.dart';
import '../domain/family_member.dart';

/// Why a registry action failed.
enum FamilyFailure {
  /// "This ID number is already registered to [family head name]".
  duplicateIdNumber,

  /// The signed-in user is not an active administrator.
  notAllowed,

  /// The family or the member does not exist.
  notFound,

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

/// The camp registry (US-03, US-04, US-05, US-13). Every method throws [FamilyException].
abstract class FamilyRepository {
  /// Fires after every saved change, so open lists can refresh.
  Stream<void> get changes;

  /// Registers a family and returns its id.
  Future<String> registerFamily({
    required String headName,
    required String idNumber,
    required String phone,
    required Set<SpecialNeed> headNeeds,
  });

  /// Saves the edited record of a family.
  Future<void> updateFamily({
    required String familyId,
    required String headName,
    required String idNumber,
    required String phone,
    required Set<SpecialNeed> headNeeds,
  });

  /// The newest [limit] families.
  Future<List<Family>> fetchFamilies({required int limit});

  /// The family with this full ID number, or every family whose head's name
  /// contains [query]. Also for the aid distributor.
  Future<List<FamilyMatch>> searchFamilies(String query);

  Future<Family> fetchFamily(String familyId);

  Future<List<FamilyMember>> fetchMembers(String familyId);

  Future<void> addMember({
    required String familyId,
    required String fullName,
    required DateTime dateOfBirth,
    required Gender gender,
    required Set<SpecialNeed> specialNeeds,
  });

  Future<void> removeMember(String memberId);
}
