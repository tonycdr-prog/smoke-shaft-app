import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smoke_shaft_app/src/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // TODO: Initialize Supabase
  // TODO: Initialize local database (Drift)
  // TODO: Initialize PowerSync

  runApp(
    const ProviderScope(
      child: SmokeShaftApp(),
    ),
  );
}
