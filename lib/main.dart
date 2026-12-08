import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/services/supabase_service.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SupabaseService.initialize();

  runApp(
    const ProviderScope(
      child: FreshFarmApp(),
    ),
  );
}
