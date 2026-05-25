import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/messaging_provider.dart';
import '../../providers/notifications_provider.dart';
import '../analytics/analytics_screen.dart';
import '../candidates/candidates_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../integrations/integrations_screen.dart';
import '../interviews/interviews_screen.dart';
import '../jobs/jobs_list_screen.dart';
import '../settings/settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selectedIndex = 0;

  static const _destinations = [
    _ShellDestination(
        label: 'Dashboard', icon: Icons.dashboard_customize_rounded),
    _ShellDestination(label: 'Jobs', icon: Icons.work_outline_rounded),
    _ShellDestination(label: 'Candidates', icon: Icons.groups_rounded),
    _ShellDestination(label: 'Analytics', icon: Icons.insights_rounded),
    _ShellDestination(label: 'Interviews', icon: Icons.event_available_rounded),
    _ShellDestination(label: 'Integrations', icon: Icons.hub_rounded),
    _ShellDestination(label: 'Settings', icon: Icons.settings_rounded),
  ];

  static const _screens = [
    DashboardScreen(),
    JobsListScreen(),
    CandidatesScreen(),
    AnalyticsScreen(),
    InterviewsScreen(),
    IntegrationsScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<MessagingProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 960;
    final authProvider = context.read<AuthProvider>();
    final messagingProvider = context.watch<MessagingProvider>();
    final notificationsProvider = context.watch<NotificationsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_destinations[selectedIndex].label),
        actions: [
          StreamBuilder(
            stream: notificationsProvider.notificationsStream,
            builder: (context, snapshot) {
              final count = (snapshot.data ?? const [])
                  .where((item) => item.isRead == false)
                  .length;
              if (count == 0) {
                return const SizedBox.shrink();
              }

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Chip(
                  avatar: const Icon(Icons.notifications_rounded, size: 18),
                  label: Text('$count unread'),
                  side: BorderSide.none,
                  backgroundColor: const Color(0xFFFFF4E5),
                ),
              );
            },
          ),
          if (messagingProvider.token != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Tooltip(
                message: 'Firebase Messaging token acquired',
                child: Chip(
                  avatar:
                      const Icon(Icons.notifications_active_rounded, size: 18),
                  label: const Text('FCM Ready'),
                  side: BorderSide.none,
                  backgroundColor: const Color(0xFFEAF2FF),
                ),
              ),
            ),
          IconButton(
            onPressed: authProvider.signOut,
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: (value) =>
                  setState(() => selectedIndex = value),
              labelType: NavigationRailLabelType.all,
              minWidth: 88,
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: FlutterLogo(size: 34),
              ),
              destinations: _destinations
                  .map(
                    (destination) => NavigationRailDestination(
                      icon: Icon(destination.icon),
                      selectedIcon: Icon(destination.icon),
                      label: Text(destination.label),
                    ),
                  )
                  .toList(),
            ),
          Expanded(
            child: Column(
              children: [
                if (messagingProvider.errorMessage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    color: const Color(0xFFFFF4E5),
                    child: Text(messagingProvider.errorMessage!),
                  ),
                Expanded(
                  child: IndexedStack(
                    index: selectedIndex,
                    children: _screens,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (value) =>
                  setState(() => selectedIndex = value),
              destinations: _destinations
                  .map(
                    (destination) => NavigationDestination(
                      icon: Icon(destination.icon),
                      label: destination.label,
                    ),
                  )
                  .toList(),
            ),
    );
  }
}

class _ShellDestination {
  const _ShellDestination({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}
