/// Supabase settings come from `--dart-define` at build time, never from the
/// source code. Example:
///
/// ```
/// flutter run -d chrome --dart-define=SUPABASE_URL=https://xxxx.supabase.co --dart-define=SUPABASE_KEY=<publishable key>
/// ```
///
/// Only the public (publishable) key goes into the app. The secret
/// service-role key is never used in Flutter code.
class Env {
  Env._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseKey = String.fromEnvironment('SUPABASE_KEY');

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}
