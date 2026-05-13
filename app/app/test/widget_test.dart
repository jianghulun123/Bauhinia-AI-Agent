import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:zijinghua/app.dart';
import 'package:zijinghua/database/app_database.dart';
import 'package:zijinghua/repositories/database_seeder.dart';
import 'package:zijinghua/services/local_providers.dart';

void main() {
  testWidgets('renders chat page', (WidgetTester tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    await database.initialize();
    await DatabaseSeeder(database).seedDefaults();
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: appDatabaseOverrides(database),
        child: const ZijinghuaApp(),
      ),
    );

    expect(find.text('对话'), findsWidgets);
  });
}
