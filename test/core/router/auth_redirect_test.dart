import 'package:flutter_test/flutter_test.dart';
import 'package:sanad/core/router/app_router.dart';
import 'package:sanad/features/auth/cubit/auth_state.dart';
import 'package:sanad/features/auth/domain/app_user.dart';
import 'package:sanad/features/auth/domain/user_role.dart';

AppUser _user(UserRole role) => AppUser(
  id: 'u1',
  email: 'test@sanad.app',
  fullName: 'Test User',
  role: role,
);

void main() {
  group('authRedirect', () {
    test('waits on the loading page while the session is being checked', () {
      expect(
        authRedirect(const AuthState.unknown(), '/admin'),
        AppRoutes.loading,
      );
      expect(
        authRedirect(const AuthState.unknown(), AppRoutes.loading),
        isNull,
      );
    });

    test('sends a signed-out visitor to the sign-in page from any page', () {
      for (final path in [
        '/',
        '/admin',
        '/distribution',
        '/family',
        AppRoutes.noPermission,
      ]) {
        expect(
          authRedirect(const AuthState.signedOut(), path),
          AppRoutes.signIn,
          reason: path,
        );
      }
      expect(
        authRedirect(const AuthState.signedOut(), AppRoutes.signIn),
        isNull,
      );
    });

    test('opens the home page of each role after sign-in', () {
      expect(
        authRedirect(
          AuthState.signedIn(_user(UserRole.admin)),
          AppRoutes.signIn,
        ),
        '/admin',
      );
      expect(
        authRedirect(
          AuthState.signedIn(_user(UserRole.distributor)),
          AppRoutes.signIn,
        ),
        '/distribution',
      );
      expect(
        authRedirect(
          AuthState.signedIn(_user(UserRole.familyHead)),
          AppRoutes.signIn,
        ),
        '/family',
      );
    });

    test(
      'shows "no permission" when a distributor opens an administrator page',
      () {
        final distributor = AuthState.signedIn(_user(UserRole.distributor));
        expect(authRedirect(distributor, '/admin'), AppRoutes.noPermission);
        expect(
          authRedirect(distributor, '/admin/users'),
          AppRoutes.noPermission,
        );
        expect(authRedirect(distributor, '/distribution'), isNull);
      },
    );

    test('lets the administrator stay on their own pages', () {
      final admin = AuthState.signedIn(_user(UserRole.admin));
      expect(authRedirect(admin, '/admin'), isNull);
      expect(authRedirect(admin, '/family'), AppRoutes.noPermission);
    });
  });

  test('UserRole.fromValue reads the database values', () {
    expect(UserRole.fromValue('admin'), UserRole.admin);
    expect(UserRole.fromValue('distributor'), UserRole.distributor);
    expect(UserRole.fromValue('family_head'), UserRole.familyHead);
    expect(UserRole.fromValue('unknown'), isNull);
    expect(UserRole.fromValue(null), isNull);
  });
}
