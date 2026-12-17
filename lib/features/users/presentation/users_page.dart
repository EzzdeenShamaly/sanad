import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/strings.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/domain/user_role.dart';
import '../cubit/users_cubit.dart';
import '../cubit/users_state.dart';
import '../data/users_repository.dart';
import '../domain/account.dart';

String usersFailureMessage(UsersFailure failure) => switch (failure) {
  UsersFailure.emailExists => AppStrings.emailExists,
  UsersFailure.notAllowed => AppStrings.notAllowed,
  UsersFailure.network => AppStrings.networkError,
};

/// The administrator's "Users" page (US-02): list, create, change role,
/// deactivate. Expects a [UsersCubit] above it.
class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final myId = context.select((AuthCubit c) => c.state.user?.id);
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.users)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('users.create'),
        onPressed: () => _openCreateDialog(context),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text(AppStrings.createAccount),
      ),
      body: BlocConsumer<UsersCubit, UsersState>(
        listenWhen: (previous, current) =>
            current.failure != null &&
            current.failure != previous.failure &&
            current.status == UsersStatus.ready,
        listener: (context, state) {
          // Create-dialog errors are shown inside the dialog.
          if (state.failure == UsersFailure.emailExists) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(usersFailureMessage(state.failure!))),
          );
        },
        builder: (context, state) {
          switch (state.status) {
            case UsersStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case UsersStatus.error:
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(usersFailureMessage(state.failure!)),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => context.read<UsersCubit>().load(),
                      child: const Text(AppStrings.retry),
                    ),
                  ],
                ),
              );
            case UsersStatus.ready:
              if (state.accounts.isEmpty) {
                return const Center(child: Text(AppStrings.noAccounts));
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: state.accounts.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) => _AccountTile(
                  account: state.accounts[i],
                  isMe: state.accounts[i].id == myId,
                  busy: state.busy,
                ),
              );
          }
        },
      ),
    );
  }

  Future<void> _openCreateDialog(BuildContext context) {
    final cubit = context.read<UsersCubit>();
    return showDialog<void>(
      context: context,
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const CreateAccountDialog()),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    required this.account,
    required this.isMe,
    required this.busy,
  });

  final Account account;
  final bool isMe;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: Key('users.tile.${account.email}'),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: account.isActive
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surfaceContainerHighest,
          child: Icon(
            account.isActive ? Icons.person : Icons.person_off,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(account.fullName),
        subtitle: Text(
          '${account.email}\n${account.role.label} · '
          '${account.isActive ? AppStrings.active : AppStrings.deactivated}',
        ),
        isThreeLine: true,
        trailing: isMe
            ? null
            : PopupMenuButton<String>(
                key: Key('users.menu.${account.email}'),
                enabled: !busy,
                onSelected: (value) => _onAction(context, value),
                itemBuilder: (_) => [
                  for (final role in UserRole.values)
                    if (role != account.role)
                      PopupMenuItem(
                        value: 'role:${role.value}',
                        child: Text('${AppStrings.changeRole}: ${role.label}'),
                      ),
                  PopupMenuItem(
                    value: account.isActive ? 'deactivate' : 'activate',
                    child: Text(
                      account.isActive
                          ? AppStrings.deactivate
                          : AppStrings.activate,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _onAction(BuildContext context, String value) async {
    final cubit = context.read<UsersCubit>();
    if (value.startsWith('role:')) {
      final role = UserRole.fromValue(value.substring(5));
      if (role != null) await cubit.changeRole(account.id, role);
      return;
    }
    if (value == 'activate') {
      await cubit.setActive(account.id, active: true);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.deactivate),
        content: const Text(AppStrings.deactivateConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            key: const Key('users.confirmDeactivate'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(AppStrings.deactivate),
          ),
        ],
      ),
    );
    if (confirmed == true) await cubit.setActive(account.id, active: false);
  }
}

/// The create form: name, email, password and a role dropdown.
class CreateAccountDialog extends StatefulWidget {
  const CreateAccountDialog({super.key});

  @override
  State<CreateAccountDialog> createState() => _CreateAccountDialogState();
}

class _CreateAccountDialogState extends State<CreateAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  UserRole? _role;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  static String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? AppStrings.fieldRequired : null;

  static String? _validateEmail(String? v) {
    final text = v?.trim() ?? '';
    if (text.isEmpty) return AppStrings.fieldRequired;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
      return AppStrings.invalidEmail;
    }
    return null;
  }

  static String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return AppStrings.fieldRequired;
    if (v.length < 8) return AppStrings.passwordTooShort;
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final created = await context.read<UsersCubit>().createAccount(
      fullName: _name.text,
      email: _email.text,
      password: _password.text,
      role: _role!,
    );
    if (created && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<UsersCubit>().state;
    return AlertDialog(
      title: const Text(AppStrings.createAccount),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.failure != null) ...[
                Text(
                  usersFailureMessage(state.failure!),
                  key: const Key('createAccount.error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                key: const Key('createAccount.name'),
                controller: _name,
                decoration: const InputDecoration(
                  labelText: AppStrings.fullName,
                ),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('createAccount.email'),
                controller: _email,
                textDirection: TextDirection.ltr,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: AppStrings.email),
                validator: _validateEmail,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('createAccount.password'),
                controller: _password,
                obscureText: true,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: AppStrings.password,
                ),
                validator: _validatePassword,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<UserRole>(
                key: const Key('createAccount.role'),
                initialValue: _role,
                decoration: const InputDecoration(labelText: AppStrings.role),
                items: [
                  for (final role in UserRole.values)
                    DropdownMenuItem(value: role, child: Text(role.label)),
                ],
                onChanged: (role) => setState(() => _role = role),
                validator: (role) =>
                    role == null ? AppStrings.fieldRequired : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: state.busy ? null : () => Navigator.pop(context),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          key: const Key('createAccount.submit'),
          onPressed: state.busy ? null : _submit,
          child: const Text(AppStrings.create),
        ),
      ],
    );
  }
}
