import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/job_model.dart';
import '../../providers/jobs_provider.dart';
import 'post_job_screen.dart';

class JobsListScreen extends StatelessWidget {
  const JobsListScreen({super.key});

  Future<void> _openJobForm(BuildContext context, {JobModel? job}) async {
    final savedJob = await Navigator.of(context).push<JobModel>(
      MaterialPageRoute(
        builder: (_) => PostJobScreen(initialJob: job),
      ),
    );

    if (!context.mounted || savedJob == null) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            job == null
                ? 'Job saved. It is now available in the Jobs and Target Job lists.'
                : 'Job updated. The latest details are now live.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final jobsProvider = context.read<JobsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jobs'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openJobForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Post Job'),
      ),
      body: StreamBuilder<List<JobModel>>(
        stream: jobsProvider.jobsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final jobs = snapshot.data ?? const <JobModel>[];
          if (jobs.isEmpty) {
            return const Center(
              child: Text('No jobs posted yet. Add your first opening.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: jobs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final job = jobs[index];
              return _JobTile(
                job: job,
                onEdit: () => _openJobForm(context, job: job),
              );
            },
          );
        },
      ),
    );
  }
}

class _JobTile extends StatelessWidget {
  const _JobTile({
    required this.job,
    required this.onEdit,
  });

  final JobModel job;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              job.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Edit'),
              ),
            ),
            const SizedBox(height: 6),
            Text(job.company),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Tag(label: 'Experience: ${job.experience}'),
                _Tag(label: 'Skills: ${job.skills}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF3FF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label),
    );
  }
}
