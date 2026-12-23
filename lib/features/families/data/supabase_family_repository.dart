import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'family_repository.dart';

/// [FamilyRepository] backed by the `register_family` SQL function.
class SupabaseFamilyRepository implements FamilyRepository {
  SupabaseFamilyRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<String> registerFamily({
    required String headName,
    required String idNumber,
    required String phone,
  }) async {
    try {
      return await _client.rpc<String>(
        'register_family',
        params: {
          'new_head_name': headName,
          'new_id_number': idNumber,
          'new_phone': phone,
        },
      );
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
    _ => const FamilyException(FamilyFailure.network),
  };
}
