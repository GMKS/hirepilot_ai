import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../screens/analytics/analytics_screen.dart';
import '../../screens/candidates/candidates_screen.dart';
import '../../screens/candidates/resume_analysis_screen.dart';
import '../../screens/integrations/integrations_screen.dart';
import '../../screens/interviews/interviews_screen.dart';
import '../../screens/jobs/jobs_list_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../widgets/dashboard_feature_card.dart';
import '../../widgets/glass_panel.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF5F8FF), Color(0xFFEAF0FF)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              GlassPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'HirePilot Dashboard',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF111C44),
                                    ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Launch jobs, upload resumes, score candidates, and schedule interviews from one workspace.',
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: authProvider.signOut,
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Logout'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: const [
                        _MetricBadge(label: 'Collections', value: '8'),
                        _MetricBadge(label: 'Starter Phase', value: 'MVP'),
                        _MetricBadge(label: 'AI Ready', value: 'FastAPI'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 720;

                  return GridView.count(
                    crossAxisCount: isWide ? 3 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: isWide ? 1.12 : 0.96,
                    children: [
                      DashboardFeatureCard(
                        title: 'Jobs',
                        subtitle: 'Post and track active openings',
                        icon: Icons.work_outline_rounded,
                        accent: const Color(0xFF4154F1),
                        onTap: () => _open(context, const JobsListScreen()),
                      ),
                      DashboardFeatureCard(
                        title: 'Candidates',
                        subtitle: 'Upload resumes and review fit',
                        icon: Icons.groups_rounded,
                        accent: const Color(0xFF0DA678),
                        onTap: () => _open(context, const CandidatesScreen()),
                      ),
                      DashboardFeatureCard(
                        title: 'Interviews',
                        subtitle: 'Schedule and monitor interviews',
                        icon: Icons.event_available_rounded,
                        accent: const Color(0xFFF58A07),
                        onTap: () => _open(context, const InterviewsScreen()),
                      ),
                      DashboardFeatureCard(
                        title: 'Resume AI',
                        subtitle: 'Run API-based resume analysis',
                        icon: Icons.auto_awesome_rounded,
                        accent: const Color(0xFF7868E6),
                        onTap: () =>
                            _open(context, const ResumeAnalysisScreen()),
                      ),
                      DashboardFeatureCard(
                        title: 'Analytics',
                        subtitle: 'Review persisted recruiter insights',
                        icon: Icons.insights_rounded,
                        accent: const Color(0xFF1B4965),
                        onTap: () => _open(context, const AnalyticsScreen()),
                      ),
                      DashboardFeatureCard(
                        title: 'Integrations',
                        subtitle: 'Automation, chatbot, and API connectors',
                        icon: Icons.hub_rounded,
                        accent: const Color(0xFF2D6A4F),
                        onTap: () => _open(context, const IntegrationsScreen()),
                      ),
                      DashboardFeatureCard(
                        title: 'Settings',
                        subtitle: 'Review messaging, notifications, and setup',
                        icon: Icons.settings_suggest_rounded,
                        accent: const Color(0xFFB8C2F6),
                        onTap: () => _open(context, const SettingsScreen()),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }
}

class _MetricBadge extends StatelessWidget {
  const _MetricBadge({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDDE5FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(label),
        ],
      ),
    );
  }
}
