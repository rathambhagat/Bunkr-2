import 'package:go_router/go_router.dart';

import '../screens/dashboard_screen.dart';
import '../screens/history_screen.dart';
import '../screens/main_shell.dart';
import '../screens/stats_screen.dart';
import '../screens/subject_detail_screen.dart';
import '../screens/timetable_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/dashboard',
  redirect: (context, state) {
    if (state.uri.path == '/') {
      return '/dashboard';
    }
    return null;
  },
  routes: <RouteBase>[
    ShellRoute(
      builder: (context, state, child) {
        return MainShell(
          currentPath: state.uri.path,
          child: child,
        );
      },
      routes: <RouteBase>[
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/timetable',
          builder: (context, state) => const TimetableScreen(),
        ),
        GoRoute(
          path: '/stats',
          builder: (context, state) => const StatsScreen(),
        ),
        GoRoute(
          path: '/history',
          builder: (context, state) => const HistoryScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/subject/:id',
      builder: (context, state) {
        return SubjectDetailScreen(
          subjectId: state.pathParameters['id'] ?? '',
        );
      },
    ),
  ],
);
