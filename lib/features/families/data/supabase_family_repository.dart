import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../domain/family.dart';
import '../domain/family_match.dart';
import '../domain/family_member.dart';
import 'family_repository.dart';

/// [FamilyRepository] backed by the registry views and SQL functions. One
/// instance lives as long as the app.
class SupabaseFamilyRepository implements FamilyRepository {
  SupabaseFamilyRepository(this._client);

  static const _familyColumns =
      'id, head_name, id_number, phone, head_special_needs, family_size, '
      'is_vulnerable';

  final sb.SupabaseClient _client;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<String> registerFamily({
    required String headName,
    required String idNumber,
    required String phone,
    required Set<SpecialNeed> headNeeds,
  }) => _save(
    () => _client.rpc<String>(
      'register_family',
      params: {
        'new_head_name': headName,
        'new_id_number': idNumber,
        'new_phone': phone,
        'new_head_special_needs': _needValues(headNeeds),
      },
    ),
  );

  @override
  Future<void> updateFamily({
    required String familyId,
    required String headName,
    required String idNumber,
    required String phone,
    required Set<SpecialNeed> headNeeds,
  }) => _save(
    () => _client.rpc<void>(
      'update_family',
      params: {
        'target_family': familyId,
        'new_head_name': headName,
        'new_id_number': idNumber,
        'new_phone': phone,
        'new_head_special_needs': _needValues(headNeeds),
      },
    ),
  );

  @override
  Future<List<Family>> fetchFamilies({required int limit}) => _guard(() async {
    final rows = await _client
        .from('family_summary')
        .select(_familyColumns)
        .order('created_at')
        .order('id')
        .limit(limit);
    return [for (final row in rows) familyFromRow(row)];
  });

  @override
  Future<List<FamilyMatch>> searchFamilies(String query) => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'search_families',
      params: {'query': query},
    );
    return [
      for (final row in rows) familyMatchFromRow(row as Map<String, dynamic>),
    ];
  });

  @override
  Future<Family> fetchFamily(String familyId) => _guard(() async {
    final row = await _client
        .from('family_summary')
        .select(_familyColumns)
        .eq('id', familyId)
        .maybeSingle();
    if (row == null) throw const FamilyException(FamilyFailure.notFound);
    return familyFromRow(row);
  });

  @override
  Future<List<FamilyMember>> fetchMembers(String familyId) => _guard(() async {
    final rows = await _client
        .from('family_member_details')
        .select(
          'id, full_name, date_of_birth, gender, special_needs, is_infant',
        )
        .eq('family_id', familyId)
        .order('date_of_birth', ascending: true)
        .order('id');
    return [for (final row in rows) familyMemberFromRow(row)];
  });

  @override
  Future<void> addMember({
    required String familyId,
    required String fullName,
    required DateTime dateOfBirth,
    required Gender gender,
    required Set<SpecialNeed> specialNeeds,
  }) => _save(
    () => _client.rpc<void>(
      'add_family_member',
      params: {
        'target_family': familyId,
        'new_full_name': fullName,
        'new_date_of_birth': dateOfBirth.toIso8601String().substring(0, 10),
        'new_gender': gender.value,
        'new_special_needs': _needValues(specialNeeds),
      },
    ),
  );

  @override
  Future<void> removeMember(String memberId) => _save(
    () => _client.rpc<void>(
      'remove_family_member',
      params: {'target_member': memberId},
    ),
  );

  static List<String> _needValues(Set<SpecialNeed> needs) => [
    for (final need in needs) need.value,
  ];

  Future<T> _save<T>(Future<T> Function() action) async {
    final result = await _guard(action);
    _changes.add(null);
    return result;
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FamilyException {
      rethrow;
    } on sb.PostgrestException catch (e) {
      throw familyExceptionFrom(e);
    } catch (_) {
      throw const FamilyException(FamilyFailure.network);
    }
  }
}

/// Translates a database error. For a used ID number the server puts the name
/// of the registered family head in the error detail.
FamilyException familyExceptionFrom(sb.PostgrestException e) {
  final detail = e.details?.toString().trim() ?? '';
  return switch (e.code) {
    '23505' => FamilyException(
      FamilyFailure.duplicateIdNumber,
      registeredTo: detail.isEmpty ? null : detail,
    ),
    '42501' => const FamilyException(FamilyFailure.notAllowed),
    // Unknown member, unknown family, or an address that is not an id at all.
    'P0002' ||
    '23503' ||
    '22P02' => const FamilyException(FamilyFailure.notFound),
    _ => const FamilyException(FamilyFailure.network),
  };
}

Family familyFromRow(Map<String, dynamic> row) => Family(
  id: row['id'] as String,
  headName: row['head_name'] as String,
  idNumber: row['id_number'] as String,
  phone: row['phone'] as String,
  size: row['family_size'] as int,
  isVulnerable: row['is_vulnerable'] as bool,
  headNeeds: _needsFrom(row['head_special_needs']),
);

FamilyMatch familyMatchFromRow(Map<String, dynamic> row) => FamilyMatch(
  id: row['id'] as String,
  headName: row['head_name'] as String,
  idNumber: row['id_number'] as String,
  size: row['family_size'] as int,
);

Set<SpecialNeed> _needsFrom(Object? column) {
  final values = column! as List<dynamic>;
  return {
    for (final need in SpecialNeed.values)
      if (values.contains(need.value)) need,
  };
}

FamilyMember familyMemberFromRow(Map<String, dynamic> row) => FamilyMember(
  id: row['id'] as String,
  fullName: row['full_name'] as String,
  dateOfBirth: DateTime.parse(row['date_of_birth'] as String),
  gender: Gender.values.firstWhere((g) => g.value == row['gender']),
  specialNeeds: _needsFrom(row['special_needs']),
  isInfant: row['is_infant'] as bool,
);
