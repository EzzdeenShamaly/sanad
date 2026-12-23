import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'features/auth/data/supabase_auth_repository.dart';
import 'features/families/data/supabase_family_repository.dart';
import 'features/users/data/supabase_users_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!Env.isConfigured) {
    runApp(const _MissingConfigApp());
    return;
  }

  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseKey,
  );
  runApp(
    SanadApp(
      authRepository: SupabaseAuthRepository(Supabase.instance.client),
      usersRepository: SupabaseUsersRepository(Supabase.instance.client),
      familyRepository: SupabaseFamilyRepository(Supabase.instance.client),
    ),
  );
}

/// Shown when the app is started without the Supabase settings.
class _MissingConfigApp extends StatelessWidget {
  const _MissingConfigApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Supabase is not configured.\n'
              'Run with --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_KEY=... (see README).',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
