import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/strings.dart';
import '../cubit/families_cubit.dart';
import '../cubit/families_state.dart';
import '../domain/family.dart';
import 'family_widgets.dart';

/// The administrator's registry list, newest family first. Expects a
/// [FamiliesCubit] above it.
class FamiliesPage extends StatelessWidget {
  const FamiliesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.familyRegistry)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('families.new'),
        onPressed: () => context.go('/admin/families/new'),
        icon: const Icon(Icons.group_add),
        label: const Text(AppStrings.newFamily),
      ),
      body: BlocBuilder<FamiliesCubit, FamiliesState>(
        builder: (context, state) {
          final cubit = context.read<FamiliesCubit>();
          if (state.failure != null) {
            return FamilyLoadError(
              failure: state.failure!,
              onRetry: cubit.load,
            );
          }
          if (state.families.isEmpty) {
            return Center(
              child: state.isLoading
                  ? const CircularProgressIndicator()
                  : const Text(AppStrings.noFamilies),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              for (final family in state.families) _FamilyTile(family: family),
              if (state.hasMore)
                Center(
                  child: TextButton(
                    key: const Key('families.more'),
                    onPressed: state.isLoading ? null : cubit.loadMore,
                    child: const Text(AppStrings.showMore),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FamilyTile extends StatelessWidget {
  const _FamilyTile({required this.family});

  final Family family;

  @override
  Widget build(BuildContext context) => Card(
    key: Key('families.tile.${family.idNumber}'),
    child: ListTile(
      title: Text(family.headName),
      subtitle: Text(
        '${AppStrings.idNumber}: ${family.idNumber}\n'
        '${AppStrings.familySize}: ${family.size}',
      ),
      isThreeLine: true,
      trailing: family.isVulnerable ? const VulnerableBadge() : null,
      onTap: () => context.go('/admin/families/${family.id}'),
    ),
  );
}
