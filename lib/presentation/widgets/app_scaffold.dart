import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/config/l10n.dart';

class AppScaffold extends ConsumerWidget {
  const AppScaffold({super.key, required this.child});

  final Widget child;

  static const _tabs = [
    _TabItem(labelKey: 'home', icon: Icons.home_rounded, location: '/home'),
    _TabItem(labelKey: 'about', icon: Icons.info_rounded, location: '/about'),
    _TabItem(labelKey: 'categories', icon: Icons.grid_view_rounded, location: '/categories'),
    _TabItem(labelKey: 'gallery', icon: Icons.photo_library_rounded, location: '/gallery'),
    _TabItem(labelKey: 'search', icon: Icons.search_rounded, location: '/search'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = GoRouterState.of(context).uri.toString();
    final loc = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(child: child),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indexForLocation(current),
        onDestinationSelected: (idx) {
          context.go(_tabs[idx].location);
        },
        destinations: [
          for (final tab in _tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              label: loc.t(tab.labelKey),
            ),
        ],
      ),
    );
  }

  int _indexForLocation(String location) {
    final idx = _tabs.indexWhere((t) => location.startsWith(t.location));
    return idx == -1 ? 0 : idx;
  }
}

class _TabItem {
  const _TabItem({required this.labelKey, required this.icon, required this.location});
  final String labelKey;
  final IconData icon;
  final String location;
}
