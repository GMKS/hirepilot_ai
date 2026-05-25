import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/analytics_snapshot_model.dart';
import '../../models/candidate_model.dart';
import '../../models/interview_model.dart';
import '../../models/job_model.dart';
import '../../providers/analytics_provider.dart';
import '../../providers/candidates_provider.dart';
import '../../providers/interviews_provider.dart';
import '../../providers/jobs_provider.dart';
import '../../providers/resume_analysis_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String? _lastSnapshotSignature;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<JobModel>>(
      stream: context.read<JobsProvider>().jobsStream,
      builder: (context, jobsSnapshot) {
        return StreamBuilder<List<CandidateModel>>(
          stream: context.read<CandidatesProvider>().candidatesStream,
          builder: (context, candidatesSnapshot) {
            return StreamBuilder<List<InterviewModel>>(
              stream: context.read<InterviewsProvider>().interviewsStream,
              builder: (context, interviewsSnapshot) {
                final jobs = jobsSnapshot.data ?? const <JobModel>[];
                final candidates =
                    candidatesSnapshot.data ?? const <CandidateModel>[];
                final interviews =
                    interviewsSnapshot.data ?? const <InterviewModel>[];
                final resumeResult =
                    context.watch<ResumeAnalysisProvider>().result;
                final averageMatch = candidates.isEmpty
                    ? 0
                    : (candidates
                                .map((candidate) => candidate.matchScore)
                                .reduce((left, right) => left + right) /
                            candidates.length)
                        .round();
                final screeningCount = candidates
                    .where((candidate) => candidate.status == 'Screening')
                    .length;
                final scheduledCount = interviews
                    .where((interview) => interview.status == 'Scheduled')
                    .length;
                final recommendation =
                    resumeResult?.recommendation ?? 'No analysis yet';

                _captureSnapshotIfNeeded(
                  context: context,
                  jobs: jobs.length,
                  candidates: candidates.length,
                  interviews: interviews.length,
                  averageMatch: averageMatch,
                  screeningCount: screeningCount,
                  scheduledCount: scheduledCount,
                  recommendation: recommendation,
                );

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      'Recruiter Analytics',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Track hiring velocity, candidate quality, and interview load from the same workspace.',
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        _AnalyticsCard(
                          title: 'Open Jobs',
                          value: '${jobs.length}',
                          subtitle: 'Live openings in Firestore',
                          color: const Color(0xFF4154F1),
                        ),
                        _AnalyticsCard(
                          title: 'Candidates',
                          value: '${candidates.length}',
                          subtitle: 'Profiles uploaded into screening',
                          color: const Color(0xFF0DA678),
                        ),
                        _AnalyticsCard(
                          title: 'Avg Match',
                          value: '$averageMatch%',
                          subtitle: 'Skill overlap across candidates',
                          color: const Color(0xFF7868E6),
                        ),
                        _AnalyticsCard(
                          title: 'Interviews',
                          value: '${interviews.length}',
                          subtitle: 'Scheduled interview load',
                          color: const Color(0xFFF58A07),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pipeline Snapshot',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            _PipelineRow(
                                label: 'Screening', value: '$screeningCount'),
                            _PipelineRow(
                                label: 'Scheduled', value: '$scheduledCount'),
                            _PipelineRow(
                                label: 'Latest AI Recommendation',
                                value: recommendation),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hiring Focus',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              jobs.isEmpty
                                  ? 'Post jobs to unlock hiring analytics.'
                                  : jobs
                                      .take(3)
                                      .map((job) =>
                                          '• ${job.title} at ${job.company}')
                                      .join('\n'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    StreamBuilder<List<AnalyticsSnapshotModel>>(
                      stream: context.read<AnalyticsProvider>().snapshotsStream,
                      builder: (context, snapshot) {
                        final history =
                            snapshot.data ?? const <AnalyticsSnapshotModel>[];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Snapshot History',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 16),
                                if (history.isEmpty)
                                  const Text(
                                      'No saved analytics snapshots yet.')
                                else
                                  ...history.take(5).map(
                                        (item) => Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 12),
                                          child: _HistoryTile(snapshot: item),
                                        ),
                                      ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  void _captureSnapshotIfNeeded({
    required BuildContext context,
    required int jobs,
    required int candidates,
    required int interviews,
    required int averageMatch,
    required int screeningCount,
    required int scheduledCount,
    required String recommendation,
  }) {
    final signature = [
      jobs,
      candidates,
      interviews,
      averageMatch,
      screeningCount,
      scheduledCount,
      recommendation,
    ].join('|');

    if (_lastSnapshotSignature == signature) {
      return;
    }

    _lastSnapshotSignature = signature;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<AnalyticsProvider>().captureSnapshot(
            openJobs: jobs,
            candidates: candidates,
            interviews: interviews,
            averageMatch: averageMatch,
            screeningCandidates: screeningCount,
            scheduledInterviews: scheduledCount,
            recommendation: recommendation,
          );
    });
  }
}

class _AnalyticsCard extends StatelessWidget {
  const _AnalyticsCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Text(subtitle),
            ],
          ),
        ),
      ),
    );
  }
}

class _PipelineRow extends StatelessWidget {
  const _PipelineRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.snapshot});

  final AnalyticsSnapshotModel snapshot;

  @override
  Widget build(BuildContext context) {
    final createdLabel =
        '${snapshot.createdAt.day}/${snapshot.createdAt.month} ${snapshot.createdAt.hour.toString().padLeft(2, '0')}:${snapshot.createdAt.minute.toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFFF7F9FF),
        border: Border.all(color: const Color(0xFFDDE5FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            createdLabel,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Jobs ${snapshot.openJobs} • Candidates ${snapshot.candidates} • Interviews ${snapshot.interviews} • Avg Match ${snapshot.averageMatch}%',
          ),
          const SizedBox(height: 6),
          Text(snapshot.recommendation),
        ],
      ),
    );
  }
}
