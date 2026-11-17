import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';

import '/app/app.dart';
import '/app/theme.dart';
import '/auth/auth_util.dart';
import '/backend/supabase.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoRouter.optionURLReflectsImperativeAPIs = true;
  usePathUrlStrategy();

  await SupabaseService.initialize();
  await AppTheme.initialize();
  await authManager.initialize();

  runApp(const ChurchFlevaApp());
}
