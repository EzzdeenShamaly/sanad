import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/auth/cubit/auth_state.dart';
import '../../features/auth/domain/user_role.dart';
import '../../features/auth/presentation/sign_in_page.dart';
import '../../features/families/cubit/families_cubit.dart';
import '../../features/families/cubit/family_details_cubit.dart';
import '../../features/families/cubit/family_form_cubit.dart';
import '../../features/families/cubit/family_search_cubit.dart';
import '../../features/families/data/family_repository.dart';
import '../../features/families/presentation/edit_family_page.dart';
import '../../features/families/presentation/families_page.dart';
import '../../features/families/presentation/family_details_page.dart';
import '../../features/families/presentation/family_form_page.dart';
import '../../features/families/presentation/family_search_page.dart';
import '../../features/home/no_permission_page.dart';
import '../../features/home/role_home_page.dart';
import '../../features/users/cubit/users_cubit.dart';
import '../../features/users/data/users_repository.dart';
import '../../features/users/presentation/users_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppRoutes {
  AppRoutes._();

  static const loading = '/loading';
  static const signIn = '/sign-in';
  static const noPermission = '/no-permission';
  static const users = '/admin/users';
  static const families = '/admin/families';
  static const newFamily = '/admin/families/new';
  static const searchFamily = '/distribution/search';
}

/// Which role may open which top-level path.
UserRole? roleOwningPath(String location) {
  for (final role in UserRole.values) {
    if (location == role.homePath || location.startsWith('${role.homePath}/')) {
      return role;
    }
  }
  return null;
}

/// The redirect rules of US-01:
/// - nobody signed in → sign-in page (so the Back button never shows data after sign-out);
/// - signed in on the sign-in page → the home page of the role;
/// - signed in on another role's page → "no permission".
String? authRedirect(AuthState auth, String location) {
  if (auth.status == AuthStatus.unknown) {
    return location == AppRoutes.loading ? null : AppRoutes.loading;
  }

  final user = auth.user;
  if (!auth.isSignedIn || user == null) {
    return location == AppRoutes.signIn ? null : AppRoutes.signIn;
  }

  if (location == AppRoutes.signIn ||
      location == AppRoutes.loading ||
      location == '/') {
    return user.role.homePath;
  }

  final owner = roleOwningPath(location);
  if (owner != null && owner != user.role) return AppRoutes.noPermission;
  return null;
}

GoRouter createRouter(
  AuthCubit authCubit, {
  UsersRepository? usersRepository,
  FamilyRepository? familyRepository,
}) {
  return GoRouter(
    initialLocation: AppRoutes.loading,
    refreshListenable: _StreamListenable(authCubit.stream),
    redirect: (context, state) =>
        authRedirect(authCubit.state, state.matchedLocation),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.signIn),
      GoRoute(
        path: AppRoutes.loading,
        builder: (_, _) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: AppRoutes.signIn, builder: (_, _) => const SignInPage()),
      GoRoute(
        path: AppRoutes.noPermission,
        builder: (_, _) => const NoPermissionPage(),
      ),
      for (final role in UserRole.values)
        GoRoute(
          path: role.homePath,
          builder: (_, _) => RoleHomePage(role: role),
          routes: [
            if (role == UserRole.admin && usersRepository != null)
              GoRoute(
                path: 'users',
                builder: (_, _) => BlocProvider(
                  create: (_) => UsersCubit(usersRepository)..load(),
                  child: const UsersPage(),
                ),
              ),
            if (role == UserRole.distributor && familyRepository != null)
              GoRoute(
                path: 'search',
                builder: (_, _) => BlocProvider(
                  create: (_) => FamilySearchCubit(familyRepository),
                  child: const FamilySearchPage(),
                ),
              ),
            if (role == UserRole.admin && familyRepository != null)
              GoRoute(
                path: 'families',
                builder: (_, _) => BlocProvider(
                  create: (_) => FamiliesCubit(familyRepository)..load(),
                  child: const FamiliesPage(),
                ),
                routes: [
                  // Before ':id', which would also match "new".
                  GoRoute(
                    path: 'new',
                    builder: (_, _) => BlocProvider(
                      create: (_) => FamilyFormCubit(familyRepository),
                      child: const FamilyFormPage(),
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, state) {
                      final id = state.pathParameters['id']!;
                      return BlocProvider(
                        key: ValueKey(id),
                        create: (_) =>
                            FamilyDetailsCubit(familyRepository, id)..load(),
                        child: const FamilyDetailsPage(),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (_, state) {
                          final id = state.pathParameters['id']!;
                          return MultiBlocProvider(
                            key: ValueKey(id),
                            providers: [
                              BlocProvider(
                                create: (_) =>
                                    FamilyDetailsCubit(familyRepository, id)
                                      ..load(),
                              ),
                              BlocProvider(
                                create: (_) => FamilyFormCubit(
                                  familyRepository,
                                  familyId: id,
                                ),
                              ),
                            ],
                            child: const EditFamilyPage(),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
    ],
  );
}

/// Lets go_router re-run [authRedirect] whenever the auth state changes.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
