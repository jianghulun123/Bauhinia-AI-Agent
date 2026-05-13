import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/chat/chat_page.dart';
import '../features/agent/agent_list_page.dart';
import '../features/memory/memory_list_page.dart';
import '../features/skill/skill_list_page.dart';
import '../features/workflow/workflow_list_page.dart';
import '../features/shizuku/shizuku_page.dart';
import '../features/settings/log_page.dart';
import '../features/settings/settings_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/chat',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/chat',
          pageBuilder: (context, state) {
            final agentId = int.tryParse(state.uri.queryParameters['agentId'] ?? '');
            return _buildPage(child: ChatPage(agentId: agentId));
          },
        ),
        GoRoute(
          path: '/agents',
          pageBuilder: (context, state) => _buildPage(child: const AgentListPage()),
        ),
        GoRoute(
          path: '/memories',
          pageBuilder: (context, state) => _buildPage(child: const MemoryListPage()),
        ),
        GoRoute(
          path: '/skills',
          pageBuilder: (context, state) => _buildPage(child: const SkillListPage()),
        ),
        GoRoute(
          path: '/workflows',
          pageBuilder: (context, state) => _buildPage(child: const WorkflowListPage()),
        ),
        GoRoute(
          path: '/shizuku',
          pageBuilder: (context, state) => _buildPage(child: const ShizukuPage()),
        ),
        GoRoute(
          path: '/settings',
          pageBuilder: (context, state) => _buildPage(child: const SettingsPage()),
        ),
        GoRoute(
          path: '/logs',
          pageBuilder: (context, state) => _buildPage(child: const LogPage()),
        ),
      ],
    ),
  ],
);

CustomTransitionPage _buildPage({required Widget child}) {
  return CustomTransitionPage(
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.12, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        )),
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Interval(0, 0.5, curve: Curves.easeOut),
          ).drive(Tween(begin: 0.0, end: 1.0)),
          child: child,
        ),
      );
    },
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionDuration: const Duration(milliseconds: 280),
  );
}

class AppShell extends StatelessWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
    );
  }
}
