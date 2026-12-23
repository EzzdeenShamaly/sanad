import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/strings.dart';
import '../cubit/family_details_cubit.dart';
import 'family_form_page.dart';
import 'family_widgets.dart';

/// Loads the saved record, then shows it in the family form (US-13). Expects a
/// [FamilyDetailsCubit] and a [FamilyFormCubit] above it.
class EditFamilyPage extends StatelessWidget {
  const EditFamilyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<FamilyDetailsCubit>();
    final family = cubit.state.family;
    if (family != null) return FamilyFormPage(family: family);
    final failure = cubit.state.failure;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.editFamily)),
      body: failure == null
          ? const Center(child: CircularProgressIndicator())
          : FamilyLoadError(failure: failure, onRetry: cubit.load),
    );
  }
}
