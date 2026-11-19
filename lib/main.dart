import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';

import '/app/app.dart';
import '/app/theme.dart';
import '/auth/auth_util.dart';
import '/backend/supabase.dart' hide AuthUser;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoRouter.optionURLReflectsImperativeAPIs = true;
  usePathUrlStrategy();

  await SupabaseService.initialize();
  await AppTheme.initialize();
  await authManager.initialize();
  _followSupabaseSession();

  runApp(const ChurchFlevaApp());
}

/// Supabase keeps the session: it restores it on launch and refreshes it.
/// The app's signed-in state follows it, so reopening the app skips sign-in
/// and resumes onboarding where it was left (see HomeRoute).
void _followSupabaseSession() {
  final auth = SupabaseService.client.auth;
  void publish(Session? session) => authUserSubject.add(
        AuthUser(loggedIn: session != null, uid: session?.user.id),
      );
  publish(auth.currentSession);
  auth.onAuthStateChange.listen((change) => publish(change.session));
}
