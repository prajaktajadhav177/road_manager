import 'package:go_router/go_router.dart';
import '../screens/dashboard_screen.dart';
import '../screens/projects_screen.dart';
import '../screens/project_details_screen.dart';
import '../screens/compare_screen.dart';
import '../screens/authority_screen.dart';
import '../screens/authority_projects_screen.dart';
import '../screens/analytics_screen.dart';
import '../screens/notifications_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
    GoRoute(path: '/projects', builder: (context, state) => const ProjectsScreen()),
    GoRoute(
      path: '/projects/:id',
      builder: (context, state) =>
          ProjectDetailsScreen(projectId: state.pathParameters['id']!),
    ),
    GoRoute(path: '/compare', builder: (context, state) => const CompareScreen()),
    GoRoute(path: '/authorities', builder: (context, state) => const AuthorityScreen()),
    GoRoute(
      path: '/authorities/:name',
      builder: (context, state) =>
          AuthorityProjectsScreen(authorityName: state.pathParameters['name']!),
    ),
    GoRoute(path: '/analytics', builder: (context, state) => const AnalyticsScreen()),
    GoRoute(path: '/notifications', builder: (context, state) => const NotificationsScreen()),
  ],
);
