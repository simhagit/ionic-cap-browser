import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';

// ---------------------------------------------------------------------------
// Badge count providers -- simple state providers for unread counts
// ---------------------------------------------------------------------------

/// Number of pending / new interest notifications (received interests, etc.)
final interestsBadgeCountProvider = StateProvider<int>((ref) => 0);

/// Number of unread chat messages across all conversations
final chatBadgeCountProvider = StateProvider<int>((ref) => 0);

// ---------------------------------------------------------------------------
// Tab definition
// ---------------------------------------------------------------------------

class _TabItem {
  const _TabItem({
    required this.path,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String path;
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

const List<_TabItem> _tabs = [
  _TabItem(
    path: '/home',
    label: 'Home',
    icon: Icons.home_outlined,
    activeIcon: Icons.home,
  ),
  _TabItem(
    path: '/search',
    label: 'Search',
    icon: Icons.search_outlined,
    activeIcon: Icons.search,
  ),
  _TabItem(
    path: '/matches',
    label: 'Matches',
    icon: Icons.favorite_outline,
    activeIcon: Icons.favorite,
  ),
  _TabItem(
    path: '/interests',
    label: 'Interests',
    icon: Icons.mail_outline,
    activeIcon: Icons.mail,
  ),
  _TabItem(
    path: '/chat',
    label: 'Chat',
    icon: Icons.chat_bubble_outline,
    activeIcon: Icons.chat_bubble,
  ),
];

// ---------------------------------------------------------------------------
// App shell widget
// ---------------------------------------------------------------------------

class AppShell extends ConsumerWidget {
  const AppShell({
    super.key,
    required this.child,
  });

  final Widget child;

  /// Determine which tab index is currently active based on the route location.
  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    for (int i = 0; i < _tabs.length; i++) {
      if (location == _tabs[i].path) return i;
    }
    return 0; // default to Home
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = _currentIndex(context);
    final interestsBadge = ref.watch(interestsBadgeCountProvider);
    final chatBadge = ref.watch(chatBadgeCountProvider);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(25),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) => _onTabTapped(context, index),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondaryLight,
          selectedFontSize: 12,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          items: [
            // Home
            BottomNavigationBarItem(
              icon: Icon(_tabs[0].icon),
              activeIcon: Icon(_tabs[0].activeIcon),
              label: _tabs[0].label,
            ),
            // Search
            BottomNavigationBarItem(
              icon: Icon(_tabs[1].icon),
              activeIcon: Icon(_tabs[1].activeIcon),
              label: _tabs[1].label,
            ),
            // Matches
            BottomNavigationBarItem(
              icon: Icon(_tabs[2].icon),
              activeIcon: Icon(_tabs[2].activeIcon),
              label: _tabs[2].label,
            ),
            // Interests (with badge)
            BottomNavigationBarItem(
              icon: _BadgeIcon(
                icon: _tabs[3].icon,
                count: interestsBadge,
              ),
              activeIcon: _BadgeIcon(
                icon: _tabs[3].activeIcon,
                count: interestsBadge,
                isActive: true,
              ),
              label: _tabs[3].label,
            ),
            // Chat (with badge)
            BottomNavigationBarItem(
              icon: _BadgeIcon(
                icon: _tabs[4].icon,
                count: chatBadge,
              ),
              activeIcon: _BadgeIcon(
                icon: _tabs[4].activeIcon,
                count: chatBadge,
                isActive: true,
              ),
              label: _tabs[4].label,
            ),
          ],
        ),
      ),
    );
  }

  void _onTabTapped(BuildContext context, int index) {
    context.go(_tabs[index].path);
  }
}

// ---------------------------------------------------------------------------
// Badge icon widget -- shows a small red circle with a count
// ---------------------------------------------------------------------------

class _BadgeIcon extends StatelessWidget {
  const _BadgeIcon({
    required this.icon,
    required this.count,
    this.isActive = false,
  });

  final IconData icon;
  final int count;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return Icon(icon);
    }

    final displayCount = count > 99 ? '99+' : count.toString();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        Positioned(
          right: -8,
          top: -4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white,
                width: 1.5,
              ),
            ),
            child: Center(
              child: Text(
                displayCount,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
