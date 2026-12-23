import 'package:flutter/material.dart';

import '../../../core/strings.dart';
import '../data/family_repository.dart';
import '../domain/family_member.dart';

String familyFailureMessage(FamilyFailure failure) => switch (failure) {
  FamilyFailure.duplicateIdNumber => AppStrings.idNumberUsed,
  FamilyFailure.notAllowed => AppStrings.notAllowed,
  FamilyFailure.notFound => AppStrings.familyNotFound,
  FamilyFailure.network => AppStrings.networkError,
};

class VulnerableBadge extends StatelessWidget {
  const VulnerableBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Chip(
      label: const Text(AppStrings.vulnerable),
      labelStyle: TextStyle(color: colors.onErrorContainer),
      backgroundColor: colors.errorContainer,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}

/// A failed load with a retry button.
class FamilyLoadError extends StatelessWidget {
  const FamilyLoadError({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  final FamilyFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(familyFailureMessage(failure)),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: onRetry, child: const Text(AppStrings.retry)),
      ],
    ),
  );
}

/// One checkbox for every special need.
class SpecialNeedsField extends StatelessWidget {
  const SpecialNeedsField({
    super.key,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });

  final Set<SpecialNeed> selected;
  final ValueChanged<Set<SpecialNeed>> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final need in SpecialNeed.values)
        CheckboxListTile(
          key: Key('need.${need.value}'),
          enabled: enabled,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(need.label),
          value: selected.contains(need),
          onChanged: (ticked) => onChanged({
            for (final other in SpecialNeed.values)
              if (other == need ? ticked! : selected.contains(other)) other,
          }),
        ),
    ],
  );
}
