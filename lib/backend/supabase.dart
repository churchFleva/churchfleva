import 'package:supabase_flutter/supabase_flutter.dart';

import '/app/config.dart';

export 'package:supabase_flutter/supabase_flutter.dart';

/// Owns the app's Supabase connection.
abstract final class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() => Supabase.initialize(
        url: AppConfig.supabaseUrl,
        anonKey: AppConfig.supabaseAnonKey,
        debug: false,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.implicit,
        ),
      );
}
