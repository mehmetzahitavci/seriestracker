import 'package:go_router/go_router.dart';
import '../ui/screens/home_screen.dart';
import '../ui/screens/detail_screen.dart';
import '../ui/screens/discover_screen.dart';
import '../ui/screens/favorites_screen.dart';
import '../ui/screens/dashboard_screen.dart';
import '../ui/screens/form_screen.dart';
import '../ui/shell/app_shell.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/discover',
            name: 'discover',
            builder: (context, state) => const DiscoverScreen(),
          ),
          GoRoute(
            path: '/favorites',
            name: 'favorites',
            builder: (context, state) => const FavoritesScreen(),
          ),
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/detail/:id',
        name: 'series_detail',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          return DetailScreen(seriesId: id);
        },
      ),
      GoRoute(
        path: '/form',
        name: 'form',
        builder: (context, state) => const FormScreen(),
      ),
      GoRoute(
        path: '/form/:id',
        name: 'form_edit',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          return FormScreen(seriesId: id);
        },
      ),
    ],
  );
}
