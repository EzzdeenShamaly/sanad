import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/strings.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/families/data/family_repository.dart';
import 'features/users/data/users_repository.dart';

class SanadApp extends StatefulWidget {
  const SanadApp({
    super.key,
    required this.authRepository,
    this.usersRepository,
    this.familyRepository,
  });

  final AuthRepository authRepository;
  final UsersRepository? usersRepository;
  final FamilyRepository? familyRepository;

  @override
  State<SanadApp> createState() => _SanadAppState();
}

class _SanadAppState extends State<SanadApp> {
  late final AuthCubit _authCubit = AuthCubit(widget.authRepository)
    ..restoreSession();
  late final GoRouter _router = createRouter(
    _authCubit,
    usersRepository: widget.usersRepository,
    familyRepository: widget.familyRepository,
  );

  @override
  void dispose() {
    _router.dispose();
    _authCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _authCubit,
      child: MaterialApp.router(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: _router,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
  }
}
