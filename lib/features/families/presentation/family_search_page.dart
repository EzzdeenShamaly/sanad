import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/strings.dart';
import '../cubit/family_search_cubit.dart';
import '../cubit/family_search_state.dart';
import '../domain/family_match.dart';
import 'family_widgets.dart';

/// The aid distributor finds a family by ID number or name (US-05). Expects a
/// [FamilySearchCubit] above it.
class FamilySearchPage extends StatefulWidget {
  const FamilySearchPage({super.key});

  @override
  State<FamilySearchPage> createState() => _FamilySearchPageState();
}

class _FamilySearchPageState extends State<FamilySearchPage> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FamilySearchCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.searchFamily)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              key: const Key('search.query'),
              controller: _query,
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                labelText: AppStrings.searchHint,
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: cubit.queryChanged,
              onSubmitted: cubit.search,
            ),
          ),
          Expanded(
            child: BlocBuilder<FamilySearchCubit, FamilySearchState>(
              builder: (context, state) => switch (state.status) {
                FamilySearchStatus.waiting => const Center(
                  child: Text(AppStrings.searchMinLength),
                ),
                FamilySearchStatus.searching => const Center(
                  child: CircularProgressIndicator(),
                ),
                FamilySearchStatus.failed => FamilyLoadError(
                  failure: state.failure!,
                  onRetry: () => cubit.search(_query.text),
                ),
                FamilySearchStatus.done when state.matches.isEmpty =>
                  const Center(child: Text(AppStrings.noFamilyFound)),
                FamilySearchStatus.done => ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: state.matches.length,
                  itemBuilder: (_, i) => _MatchCard(match: state.matches[i]),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.match});

  final FamilyMatch match;

  @override
  Widget build(BuildContext context) => Card(
    key: Key('search.match.${match.idNumber}'),
    child: ListTile(
      title: Text(match.headName),
      // Tents are built in Sprint 3.
      subtitle: Text(
        '${AppStrings.idNumber}: ${match.idNumber}\n'
        '${AppStrings.tent}: ${AppStrings.noTentYet} · '
        '${AppStrings.familySize}: ${match.size}',
      ),
      isThreeLine: true,
    ),
  );
}
