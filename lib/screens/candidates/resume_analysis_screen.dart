import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/resume_analysis_provider.dart';

class ResumeAnalysisScreen extends StatefulWidget {
  const ResumeAnalysisScreen({super.key});

  @override
  State<ResumeAnalysisScreen> createState() => _ResumeAnalysisScreenState();
}

class _ResumeAnalysisScreenState extends State<ResumeAnalysisScreen> {
  final resumeController = TextEditingController();
  final jobDescriptionController = TextEditingController();

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    await context.read<ResumeAnalysisProvider>().analyzeResume(
          resumeText: resumeController.text.trim(),
          jobDescription: jobDescriptionController.text.trim(),
        );
  }

  @override
  void dispose() {
    resumeController.dispose();
    jobDescriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResumeAnalysisProvider>();
    final result = provider.result;

    return Scaffold(
      appBar: AppBar(title: const Text('AI Resume Analysis')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: resumeController,
            maxLines: 8,
            decoration: const InputDecoration(
              labelText: 'Resume Text',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: jobDescriptionController,
            maxLines: 8,
            decoration: const InputDecoration(
              labelText: 'Job Description',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: provider.isLoading ? null : _submit,
            icon: const Icon(Icons.auto_awesome_rounded),
            label: Text(provider.isLoading ? 'Analyzing...' : 'Analyze Resume'),
          ),
          if (provider.errorMessage != null) ...[
            const SizedBox(height: 16),
            Text(
              provider.errorMessage!,
              style: const TextStyle(color: Colors.redAccent),
            ),
          ],
          if (result != null) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${result.matchScore}% Match',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                    const SizedBox(height: 8),
                    Text(result.recommendation),
                    const SizedBox(height: 16),
                    const Text('Strengths',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    ...result.strengths.map((item) => Text('• $item')),
                    if (result.weaknesses.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text('Weaknesses',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      ...result.weaknesses.map((item) => Text('• $item')),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
