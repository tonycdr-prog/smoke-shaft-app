import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Routes enumeration for type-safe navigation
enum AppRoute {
  splash('/'),
  login('/login'),
  home('/home'),
  visits('/visits'),
  visitDetail('/visits/:id'),
  assets('/assets'),
  assetDetail('/assets/:id'),
  reports('/reports'),
  settings('/settings');

  final String path;
  const AppRoute(this.path);
}

/// App router provider
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoute.splash.path,
    debugLogDiagnostics: true,
    routes: [
      // Splash / Loading screen
      GoRoute(
        path: AppRoute.splash.path,
        name: 'splash',
        builder: (context, state) => const _PlaceholderScreen(title: 'Loading...'),
      ),

      // Auth routes
      GoRoute(
        path: AppRoute.login.path,
        name: 'login',
        builder: (context, state) => const _PlaceholderScreen(title: 'Login'),
      ),

      // Main shell with bottom navigation
      ShellRoute(
        builder: (context, state, child) => _MainShell(child: child),
        routes: [
          // Home / Dashboard
          GoRoute(
            path: AppRoute.home.path,
            name: 'home',
            builder: (context, state) => const _PlaceholderScreen(title: 'Home'),
          ),

          // Visits
          GoRoute(
            path: AppRoute.visits.path,
            name: 'visits',
            builder: (context, state) => const _PlaceholderScreen(title: 'Visits'),
            routes: [
              GoRoute(
                path: ':id',
                name: 'visitDetail',
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return _PlaceholderScreen(title: 'Visit $id');
                },
              ),
            ],
          ),

          // Assets
          GoRoute(
            path: AppRoute.assets.path,
            name: 'assets',
            builder: (context, state) => const _PlaceholderScreen(title: 'Assets'),
            routes: [
              GoRoute(
                path: ':id',
                name: 'assetDetail',
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return _PlaceholderScreen(title: 'Asset $id');
                },
              ),
            ],
          ),

          // Reports
          GoRoute(
            path: AppRoute.reports.path,
            name: 'reports',
            builder: (context, state) => const _PlaceholderScreen(title: 'Reports'),
          ),

          // Settings
          GoRoute(
            path: AppRoute.settings.path,
            name: 'settings',
            builder: (context, state) => const _PlaceholderScreen(title: 'Settings'),
          ),
        ],
      ),
    ],
  );
});

/// Main shell with bottom navigation bar (5 tabs as per spec)
class _MainShell extends StatelessWidget {
  final Widget child;

  const _MainShell({required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith(AppRoute.home.path)) return 0;
    if (location.startsWith(AppRoute.visits.path)) return 1;
    if (location.startsWith(AppRoute.assets.path)) return 2;
    if (location.startsWith(AppRoute.reports.path)) return 3;
    if (location.startsWith(AppRoute.settings.path)) return 4;
    return 0;
  }

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(AppRoute.home.path);
      case 1:
        context.go(AppRoute.visits.path);
      case 2:
        context.go(AppRoute.assets.path);
      case 3:
        context.go(AppRoute.reports.path);
      case 4:
        context.go(AppRoute.settings.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) => _onItemTapped(context, index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today),
            label: 'Visits',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2),
            label: 'Assets',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description_outlined),
            activeIcon: Icon(Icons.description),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

/// Placeholder screen for routes not yet implemented
class _PlaceholderScreen extends StatelessWidget {
  final String title;

  const _PlaceholderScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Coming soon',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
