import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/domain/user_role.dart';
import '../data/users_repository.dart';
import '../domain/account.dart';
import 'users_state.dart';

class UsersCubit extends Cubit<UsersState> {
  UsersCubit(this._repository) : super(const UsersState());

  final UsersRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: UsersStatus.loading, clearFailure: true));
    try {
      final accounts = await _repository.fetchAccounts();
      emit(UsersState(status: UsersStatus.ready, accounts: accounts));
    } on UsersException catch (e) {
      emit(state.copyWith(status: UsersStatus.error, failure: e.failure));
    }
  }

  /// Returns true when the account was created, so the dialog can close.
  Future<bool> createAccount({
    required String fullName,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    emit(state.copyWith(busy: true, clearFailure: true));
    try {
      final account = await _repository.createAccount(
        fullName: fullName,
        email: email,
        password: password,
        role: role,
      );
      emit(state.copyWith(busy: false, accounts: [...state.accounts, account]));
      return true;
    } on UsersException catch (e) {
      emit(state.copyWith(busy: false, failure: e.failure));
      return false;
    }
  }

  Future<void> changeRole(String accountId, UserRole role) => _update(
    accountId,
    () => _repository.changeRole(accountId: accountId, role: role),
    (account) => account.copyWith(role: role),
  );

  Future<void> setActive(String accountId, {required bool active}) => _update(
    accountId,
    () => _repository.setActive(accountId: accountId, active: active),
    (account) => account.copyWith(isActive: active),
  );

  Future<void> _update(
    String accountId,
    Future<void> Function() save,
    Account Function(Account) change,
  ) async {
    emit(state.copyWith(busy: true, clearFailure: true));
    try {
      await save();
      emit(
        state.copyWith(
          busy: false,
          accounts: [
            for (final account in state.accounts)
              account.id == accountId ? change(account) : account,
          ],
        ),
      );
    } on UsersException catch (e) {
      emit(state.copyWith(busy: false, failure: e.failure));
    }
  }
}
