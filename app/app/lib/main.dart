import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'database/app_database.dart';
import 'repositories/database_seeder.dart';
import 'services/local_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFFFFFFF),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  final database = AppDatabase();
  await database.initialize();
  try {
    await DatabaseSeeder(database).seedDefaults();
  } catch (e) {
    debugPrint('[Zijinghua] Seeder failed: $e');
  }

  runApp(
    ProviderScope(
      overrides: appDatabaseOverrides(database),
      child: const ZijinghuaApp(),
    ),
  );
}
