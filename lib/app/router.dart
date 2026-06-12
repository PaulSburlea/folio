import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/insights/presentation/insights_screen.dart';
import '../features/library/presentation/library_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/book/presentation/book_detail_screen.dart';
import '../features/session/presentation/session_screen.dart';
import '../features/notes/presentation/notes_screen.dart';
import '../features/scanner/presentation/scanner_screen.dart';
import '../shared/widgets/floating_dock.dart';
import '../shared/widgets/active_session_chip.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

CustomTransitionPage _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

final routerProvider = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/library',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, state) => _fadePage(state, const InsightsScreen()),
        ),
        GoRoute(
          path: '/library',
          pageBuilder: (context, state) => _fadePage(state, const LibraryScreen()),
          routes: [
            GoRoute(
              path: ':bookId',
              pageBuilder: (context, state) => _fadePage(state, BookDetailScreen(
                bookId: int.parse(state.pathParameters['bookId']!),
              )),
              routes: [
                GoRoute(
                  path: 'session',
                  pageBuilder: (context, state) => _fadePage(state, SessionScreen(
                    bookId: int.parse(state.pathParameters['bookId']!),
                  )),
                ),
                GoRoute(
                  path: 'notes',
                  pageBuilder: (context, state) => _fadePage(state, NotesScreen(
                    bookId: int.parse(state.pathParameters['bookId']!),
                  )),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/search',
          pageBuilder: (context, state) => _fadePage(state, const SearchScreen()),
        ),
        GoRoute(
          path: '/settings',
          pageBuilder: (context, state) => _fadePage(state, const SettingsScreen()),
        ),
      ],
    ),
    GoRoute(
      path: '/scanner',
      pageBuilder: (context, state) => _fadePage(state, const ScannerScreen()),
    ),
  ],
);

class AppShell extends StatefulWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  DockTab? _activeTabGoRouter(String location) {
    if (location == '/') return DockTab.insights;
    if (location.startsWith('/library')) return DockTab.library;
    return null;
  }

  List<DockAction> _actionsForLocation(BuildContext context, String location) {
    return [
      DockAction(icon: Icons.search_rounded, label: 'Search',
        onTap: () => context.push('/search')),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final activeTab = _activeTabGoRouter(location);
    final bottom = MediaQuery.of(context).padding.bottom;
    final dockBottomInset = bottom > 0 ? bottom + 8 : 24.0;

    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          widget.child,
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.fromLTRB(32, 0, 32, dockBottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ActiveSessionChip(),
                  const SizedBox(height: 8),
                  FloatingDock(
                    activeTab: activeTab,
                    isSearchActive: location == '/search',
                    isSettingsActive: location == '/settings',
                    onTabChanged: (tab) {
                      switch (tab) {
                        case DockTab.library: context.go('/library');
                        case DockTab.insights: context.go('/');
                      }
                    },
                    onSettingsTap: () => context.push('/settings'),
                    actions: _actionsForLocation(context, location),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
