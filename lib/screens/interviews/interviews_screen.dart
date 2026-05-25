import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/interview_model.dart';
import '../../providers/interviews_provider.dart';
import 'schedule_interview_screen.dart';

class InterviewsScreen extends StatelessWidget {
  const InterviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<InterviewsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Interviews')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final scheduled = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const ScheduleInterviewScreen()),
          );

          if (!context.mounted || scheduled != true) {
            return;
          }

          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text(
                  'Interview scheduled. It is now saved in Firestore and visible in the Interviews list.',
                ),
              ),
            );
        },
        icon: const Icon(Icons.add_alert_rounded),
        label: const Text('Schedule'),
      ),
      body: StreamBuilder<List<InterviewModel>>(
        stream: provider.interviewsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final interviews = snapshot.data ?? const <InterviewModel>[];
          if (interviews.isEmpty) {
            return const Center(child: Text('No interviews scheduled yet.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: interviews.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final interview = interviews[index];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(interview.mode),
                  subtitle: Text(
                    '${DateFormat.yMMMd().add_jm().format(interview.scheduledAt)}\nStatus: ${interview.status}',
                  ),
                  trailing:
                      Text(interview.notes.isEmpty ? 'No notes' : 'Notes'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
