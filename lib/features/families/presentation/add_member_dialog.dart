import 'package:flutter/material.dart';

import '../../../core/strings.dart';
import '../cubit/family_details_cubit.dart';
import '../data/family_repository.dart';
import '../domain/family_member.dart';
import 'family_details_page.dart' show formatDate;
import 'family_widgets.dart';

/// Name, date of birth, gender and special needs of a new member.
class AddMemberDialog extends StatefulWidget {
  const AddMemberDialog({super.key, required this.cubit});

  final FamilyDetailsCubit cubit;

  @override
  State<AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<AddMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _dateText = TextEditingController();
  Set<SpecialNeed> _needs = {};
  DateTime? _dateOfBirth;
  Gender? _gender;
  FamilyFailure? _failure;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _dateText.dispose();
    super.dispose();
  }

  static String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? AppStrings.fieldRequired : null;

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? today,
      firstDate: DateTime(today.year - 120),
      lastDate: today,
      initialDatePickerMode: DatePickerMode.year,
    );
    if (date == null || !mounted) return;
    setState(() => _dateOfBirth = date);
    _dateText.text = formatDate(date);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _failure = null;
    });
    final failure = await widget.cubit.addMember(
      fullName: _name.text,
      dateOfBirth: _dateOfBirth!,
      gender: _gender!,
      specialNeeds: _needs,
    );
    if (!mounted) return;
    if (failure == null) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _saving = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppStrings.addMember),
      scrollable: true,
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_failure != null) ...[
                Text(
                  familyFailureMessage(_failure!),
                  key: const Key('member.error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                key: const Key('member.name'),
                controller: _name,
                decoration: const InputDecoration(
                  labelText: AppStrings.fullName,
                ),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('member.dateOfBirth'),
                controller: _dateText,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: AppStrings.dateOfBirth,
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                validator: _required,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Gender>(
                key: const Key('member.gender'),
                initialValue: _gender,
                decoration: const InputDecoration(labelText: AppStrings.gender),
                items: [
                  for (final gender in Gender.values)
                    DropdownMenuItem(value: gender, child: Text(gender.label)),
                ],
                onChanged: (gender) => setState(() => _gender = gender),
                validator: (gender) =>
                    gender == null ? AppStrings.fieldRequired : null,
              ),
              const SizedBox(height: 16),
              const Text(AppStrings.specialNeeds),
              SpecialNeedsField(
                selected: _needs,
                onChanged: (needs) => setState(() => _needs = needs),
              ),
              Text(
                AppStrings.infantNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          key: const Key('member.save'),
          onPressed: _saving ? null : _submit,
          child: const Text(AppStrings.save),
        ),
      ],
    );
  }
}
