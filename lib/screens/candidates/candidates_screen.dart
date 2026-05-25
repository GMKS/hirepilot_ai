import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/candidate_model.dart';
import '../../providers/candidates_provider.dart';
import 'resume_analysis_screen.dart';
import 'resume_upload_screen.dart';

class CandidatesScreen extends StatelessWidget {
  const CandidatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final candidatesProvider = context.read<CandidatesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Candidates')),
      body: StreamBuilder<List<CandidateModel>>(
        stream: candidatesProvider.candidatesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final candidates = snapshot.data ?? const <CandidateModel>[];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  ElevatedButton.icon(
                    onPressed: () async {
                      final uploaded = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                            builder: (_) => const ResumeUploadScreen()),
                      );

                      if (!context.mounted || uploaded != true) {
                        return;
                      }

                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Candidate uploaded. It is now saved in Firestore and visible in the Candidates list.',
                            ),
                          ),
                        );
                    },
                    icon: const Icon(Icons.upload_file_rounded),
                    label: const Text('Upload Resume'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const ResumeAnalysisScreen()),
                      );
                    },
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: const Text('Analyze Resume'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (candidates.isEmpty)
                const Center(
                    child: Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: Text('No candidates uploaded yet.'),
                ))
              else
                ...candidates.map((candidate) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          title: Text(candidate.name),
                          subtitle:
                              Text('${candidate.email}\n${candidate.skills}'),
                          isThreeLine: true,
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE9F7F1),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text('${candidate.matchScore}% match'),
                          ),
                        ),
                      ),
                    )),
            ],
          );
        },
      ),
    );
  }
}
