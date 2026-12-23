import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/strings.dart';
import '../cubit/family_form_cubit.dart';
import '../cubit/family_form_state.dart';
import '../data/family_repository.dart';
import '../domain/family.dart';
import '../domain/family_member.dart';
import '../domain/id_number.dart';
import 'family_widgets.dart';

/// The family form of the administrator: "New family" (US-03), emptied after
/// each save for the next family, or the edit form of [family] (US-13), which
/// returns to the family page. Expects a [FamilyFormCubit] above it.
class FamilyFormPage extends StatefulWidget {
  const FamilyFormPage({super.key, this.family});

  /// The saved record to edit, or null for a new family.
  final Family? family;

  @override
  State<FamilyFormPage> createState() => _FamilyFormPageState();
}

class _FamilyFormPageState extends State<FamilyFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _headName = TextEditingController(text: widget.family?.headName);
  late final _idNumber = TextEditingController(text: widget.family?.idNumber);
  late final _phone = TextEditingController(text: widget.family?.phone);
  late Set<SpecialNeed> _headNeeds = widget.family?.headNeeds ?? {};

  @override
  void dispose() {
    _headName.dispose();
    _idNumber.dispose();
    _phone.dispose();
    super.dispose();
  }

  static String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? AppStrings.fieldRequired : null;

  static String? _validateIdNumber(String? v) =>
      _required(v) ?? (isValidIdNumber(v!) ? null : AppStrings.idNumberDigits);

  static String? _duplicateMessage(FamilyFormState state) {
    if (state.failure != FamilyFailure.duplicateIdNumber) return null;
    final name = state.registeredTo;
    return name == null
        ? AppStrings.idNumberUsed
        : AppStrings.idNumberUsedBy(name);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<FamilyFormCubit>().save(
      headName: _headName.text,
      idNumber: _idNumber.text,
      phone: _phone.text,
      headNeeds: _headNeeds,
    );
  }

  void _onStateChanged(BuildContext context, FamilyFormState state) {
    final String message;
    if (state.status == FamilyFormStatus.saved && widget.family != null) {
      context.pop();
      message = AppStrings.familyUpdated;
    } else if (state.status == FamilyFormStatus.saved) {
      _headName.clear();
      _idNumber.clear();
      _phone.clear();
      setState(() => _headNeeds = {});
      message = AppStrings.familyRegistered;
    } else if (state.failure == null ||
        state.failure == FamilyFailure.duplicateIdNumber) {
      return; // The duplicate message is shown under the ID number field.
    } else {
      message = familyFailureMessage(state.failure!);
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.family == null ? AppStrings.newFamily : AppStrings.editFamily,
        ),
      ),
      body: BlocConsumer<FamilyFormCubit, FamilyFormState>(
        listener: _onStateChanged,
        builder: (context, state) => Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      key: const Key('family.headName'),
                      controller: _headName,
                      enabled: !state.isSaving,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: AppStrings.headName,
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('family.idNumber'),
                      controller: _idNumber,
                      enabled: !state.isSaving,
                      textDirection: TextDirection.ltr,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: AppStrings.idNumber,
                        errorMaxLines: 2,
                      ),
                      forceErrorText: _duplicateMessage(state),
                      onChanged: (_) =>
                          context.read<FamilyFormCubit>().idNumberChanged(),
                      validator: _validateIdNumber,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('family.phone'),
                      controller: _phone,
                      enabled: !state.isSaving,
                      textDirection: TextDirection.ltr,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: AppStrings.phone,
                      ),
                      validator: _required,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 16),
                    const Text(AppStrings.headSpecialNeeds),
                    SpecialNeedsField(
                      enabled: !state.isSaving,
                      selected: _headNeeds,
                      onChanged: (needs) => setState(() => _headNeeds = needs),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      key: const Key('family.save'),
                      onPressed: state.isSaving ? null : _submit,
                      child: const Text(AppStrings.save),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
