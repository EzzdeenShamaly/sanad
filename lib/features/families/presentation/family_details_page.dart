import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/strings.dart';
import '../cubit/family_details_cubit.dart';
import '../cubit/family_details_state.dart';
import '../domain/family.dart';
import '../domain/family_member.dart';
import 'add_member_dialog.dart';
import 'family_widgets.dart';

String formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

/// A family with its members and special needs (US-04). Expects a
/// [FamilyDetailsCubit] above it.
class FamilyDetailsPage extends StatelessWidget {
  const FamilyDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FamilyDetailsCubit>();
    return BlocBuilder<FamilyDetailsCubit, FamilyDetailsState>(
      builder: (context, state) {
        final family = state.family;
        return Scaffold(
          appBar: AppBar(
            title: Text(family?.headName ?? ''),
            actions: [
              if (family != null)
                IconButton(
                  key: const Key('family.edit'),
                  tooltip: AppStrings.editFamily,
                  icon: const Icon(Icons.edit),
                  onPressed: () =>
                      context.go('/admin/families/${family.id}/edit'),
                ),
            ],
          ),
          floatingActionButton: family == null
              ? null
              : FloatingActionButton.extended(
                  key: const Key('family.addMember'),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => AddMemberDialog(cubit: cubit),
                  ),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text(AppStrings.addMember),
                ),
          body: state.failure != null
              ? FamilyLoadError(failure: state.failure!, onRetry: cubit.load)
              : family == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [
                    _FamilyCard(family: family),
                    const SizedBox(height: 16),
                    Text(
                      AppStrings.members,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    if (state.members.isEmpty)
                      const Text(AppStrings.noMembers)
                    else
                      for (final member in state.members)
                        _MemberTile(member: member),
                  ],
                ),
        );
      },
    );
  }
}

class _FamilyCard extends StatelessWidget {
  const _FamilyCard({required this.family});

  final Family family;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text('${AppStrings.familySize}: ${family.size}'),
      subtitle: Text(
        [
          '${AppStrings.idNumber}: ${family.idNumber}',
          '${AppStrings.phone}: ${family.phone}',
          if (family.headNeeds.isNotEmpty)
            '${AppStrings.headSpecialNeeds}: '
                '${family.headNeeds.map((need) => need.label).join(' · ')}',
        ].join('\n'),
      ),
      isThreeLine: true,
      trailing: family.isVulnerable ? const VulnerableBadge() : null,
    ),
  );
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member});

  final FamilyMember member;

  @override
  Widget build(BuildContext context) {
    final marks = [
      if (member.isInfant) AppStrings.infant,
      for (final need in member.specialNeeds) need.label,
    ];
    return Card(
      child: ListTile(
        title: Text(member.fullName),
        subtitle: Text(
          [
            '${member.gender.label} · ${formatDate(member.dateOfBirth)}',
            if (marks.isNotEmpty) marks.join(' · '),
          ].join('\n'),
        ),
        trailing: IconButton(
          key: Key('member.remove.${member.id}'),
          tooltip: AppStrings.removeMember,
          icon: const Icon(Icons.person_remove),
          onPressed: () => _remove(context),
        ),
      ),
    );
  }

  Future<void> _remove(BuildContext context) async {
    final cubit = context.read<FamilyDetailsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.removeMember),
        content: Text(AppStrings.removeMemberConfirm(member.fullName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            key: const Key('member.confirmRemove'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(AppStrings.remove),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final failure = await cubit.removeMember(member.id);
    if (failure == null) return;
    messenger.showSnackBar(
      SnackBar(content: Text(familyFailureMessage(failure))),
    );
  }
}
