import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppDrawer extends StatelessWidget {
  final String currentRoute;

  const AppDrawer({super.key, required this.currentRoute});

  void goTo(BuildContext context, String route) {
    Navigator.pop(context);
    if (currentRoute != route) {
      context.go(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Icon(Icons.construction, color: primary, size: 32),
                  const SizedBox(width: 12),
                  const Text(
                    'Road Monitoring\nDashboard',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.dashboard_outlined,
                  color: currentRoute == '/' ? primary : null),
              title: const Text('Dashboard'),
              selected: currentRoute == '/',
              onTap: () => goTo(context, '/'),
            ),
            ListTile(
              leading: Icon(Icons.list_alt_outlined,
                  color: currentRoute == '/projects' ? primary : null),
              title: const Text('Projects'),
              selected: currentRoute == '/projects',
              onTap: () => goTo(context, '/projects'),
            ),
            ListTile(
              leading: Icon(Icons.compare_arrows_outlined,
                  color: currentRoute == '/compare' ? primary : null),
              title: const Text('Compare Projects'),
              selected: currentRoute == '/compare',
              onTap: () => goTo(context, '/compare'),
            ),
            ListTile(
              leading: Icon(Icons.account_balance_outlined,
                  color: currentRoute == '/authorities' ? primary : null),
              title: const Text('Authority Performance'),
              selected: currentRoute == '/authorities',
              onTap: () => goTo(context, '/authorities'),
            ),
            ListTile(
              leading: Icon(Icons.bar_chart_outlined,
                  color: currentRoute == '/analytics' ? primary : null),
              title: const Text('Analytics'),
              selected: currentRoute == '/analytics',
              onTap: () => goTo(context, '/analytics'),
            ),
            ListTile(
              leading: Icon(Icons.notifications_outlined,
                  color: currentRoute == '/notifications' ? primary : null),
              title: const Text('Notifications'),
              selected: currentRoute == '/notifications',
              onTap: () => goTo(context, '/notifications'),
            ),
          ],
        ),
      ),
    );
  }
}
