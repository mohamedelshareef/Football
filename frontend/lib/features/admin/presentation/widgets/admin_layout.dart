import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminLayout extends StatelessWidget {
  final Widget child;

  const AdminLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Only show sidebar on larger screens or use a Drawer for mobile
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: isDesktop ? null : AppBar(title: const Text('Admin Portal')),
      drawer: !isDesktop ? const _AdminSidebar() : null,
      body: Row(
        children: [
          if (isDesktop) const SizedBox(width: 250, child: _AdminSidebar()),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _AdminSidebar extends StatelessWidget {
  const _AdminSidebar();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.blueGrey[900],
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(24.0),
            child: Text(
              'Admin Portal',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _SidebarItem(
            icon: Icons.dashboard,
            title: 'Dashboard',
            route: '/admin/dashboard',
          ),
          _SidebarItem(
            icon: Icons.bar_chart,
            title: 'Analytics',
            route: '/admin/analytics',
          ),
          _SidebarItem(
            icon: Icons.settings,
            title: 'Settings',
            route: '/admin/settings',
          ),
          _SidebarItem(
            icon: Icons.emoji_events,
            title: 'Tournaments',
            route: '/admin/tournaments',
          ),
          _SidebarItem(
            icon: Icons.sports_soccer,
            title: 'Matches',
            route: '/admin/matches',
          ),
          _SidebarItem(
            icon: Icons.people,
            title: 'Users',
            route: '/admin/users',
          ),
          _SidebarItem(
            icon: Icons.gavel,
            title: 'Moderation',
            route: '/admin/moderation',
          ),
          _SidebarItem(
            icon: Icons.card_giftcard,
            title: 'Prizes',
            route: '/admin/prize_mgr',
          ),
          _SidebarItem(
            icon: Icons.campaign,
            title: 'Broadcasts',
            route: '/admin/broadcasts',
          ),
          _SidebarItem(
            icon: Icons.view_carousel,
            title: 'CMS',
            route: '/admin/cms',
          ),
          _SidebarItem(
            icon: Icons.history,
            title: 'Audit Logs',
            route: '/admin/audit',
          ),
          const Spacer(),
          _SidebarItem(
            icon: Icons.logout,
            title: 'Exit Admin',
            route: '/',
            isDestructive: true,
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String route;
  final bool isDestructive;

  const _SidebarItem({
    required this.icon,
    required this.title,
    required this.route,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    // Basic active state check logic could go here
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? Colors.redAccent : Colors.white70,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.redAccent : Colors.white,
        ),
      ),
      onTap: () {
        context.go(route);
      },
    );
  }
}
