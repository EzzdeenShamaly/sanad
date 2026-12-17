import 'package:equatable/equatable.dart';

import '../data/users_repository.dart';
import '../domain/account.dart';

enum UsersStatus { loading, ready, error }

class UsersState extends Equatable {
  const UsersState({
    this.status = UsersStatus.loading,
    this.accounts = const [],
    this.failure,
    this.busy = false,
  });

  final UsersStatus status;
  final List<Account> accounts;

  /// The failure of the last action, shown to the administrator.
  final UsersFailure? failure;

  /// True while a create, role or status change is being saved.
  final bool busy;

  UsersState copyWith({
    UsersStatus? status,
    List<Account>? accounts,
    UsersFailure? failure,
    bool clearFailure = false,
    bool? busy,
  }) => UsersState(
    status: status ?? this.status,
    accounts: accounts ?? this.accounts,
    failure: clearFailure ? null : failure ?? this.failure,
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [status, accounts, failure, busy];
}
