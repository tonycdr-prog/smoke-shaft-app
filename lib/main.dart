import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smoke_shaft_app/src/app.dart';
import 'package:smoke_shaft_app/src/core/supabase/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase (if configured)
  await SupabaseConfig.initialize();

  // TODO: Initialize local database (Drift)
  // TODO: Initialize PowerSync

  runApp(
    const ProviderScope(
      child: SmokeShaftApp(),
    ),
  );
}
