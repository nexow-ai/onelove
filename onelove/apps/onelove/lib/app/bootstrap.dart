import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/app/app.dart';
import 'package:onelove/app/router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// From --dart-define-from-file=env/dev.json or env/prod.json.
const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

Future<void> bootstrap({List<RouteBase> devRoutes = const []}) async {
  if (_supabaseUrl.isEmpty || _supabaseKey.isEmpty) {
    throw StateError('Run with --dart-define-from-file=env/dev.json (see the Makefile).');
  }
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: _supabaseUrl, publishableKey: _supabaseKey);
  runApp(ProviderScope(overrides: [devRoutesProvider.overrideWithValue(devRoutes)], child: const OneLoveApp()));
}
