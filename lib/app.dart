import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'common/theme/app_theme.dart';
import 'router/app_router.dart';

class ZijinghuaApp extends ConsumerWidget {
  const ZijinghuaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: '紫荆花',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.personaTheme,
      routerConfig: appRouter,
    );
  }
}
