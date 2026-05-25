import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/matching_utils.dart';
import '../../core/utils/validators.dart';
import '../../models/candidate_model.dart';
import '../../models/job_model.dart';
import '../../providers/candidates_provider.dart';
import '../../providers/jobs_provider.dart';

class ResumeUploadScreen extends StatefulWidget {
  const ResumeUploadScreen({super.key});

  @override
  State<ResumeUploadScreen> createState() => _ResumeUploadScreenState();
}

class _ResumeUploadScreenState extends State<ResumeUploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final skillsController = TextEditingController();

  PlatformFile? selectedFile;
  JobModel? selectedJob;

  JobModel? _selectedJobFrom(List<JobModel> jobs) {
    final currentJobId = selectedJob?.id;
    if (currentJobId == null) {
      return null;
    }

    for (final job in jobs) {
      if (job.id == currentJobId) {
        return job;
      }
    }

    return null;
  }

  Future<void> _pickResume() async {
    final result = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'doc', 'docx'],
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        selectedFile = result.files.single;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedJob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a target job before uploading.')),
      );
      return;
    }

    if (selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select a resume file before uploading the candidate.'),
        ),
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(context);

    final bytes = selectedFile!.bytes;
    if (bytes == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('The selected file could not be read.')),
      );
      return;
    }

    final candidate = CandidateModel(
      id: const Uuid().v4(),
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      skills: skillsController.text.trim(),
      resumeUrl: '',
      appliedJobId: selectedJob!.id,
      matchScore:
          calculateMatch(skillsController.text.trim(), selectedJob!.skills),
      status: 'Screening',
      createdAt: DateTime.now(),
    );

    try {
      await context.read<CandidatesProvider>().addCandidate(
            candidate: candidate,
            fileName: selectedFile!.name,
            resumeBytes: Uint8List.fromList(bytes),
          );
    } catch (_) {
      if (!mounted) {
        return;
      }

      final errorMessage = context.read<CandidatesProvider>().errorMessage;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              errorMessage ??
                  'Unable to upload the candidate right now. Please try again.',
            ),
          ),
        );
      return;
    }

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    skillsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final candidatesProvider = context.watch<CandidatesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Upload Resume')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameController,
                validator: (value) =>
                    AppValidators.requiredField('Candidate name', value),
                decoration: const InputDecoration(labelText: 'Candidate Name'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: emailController,
                validator: AppValidators.email,
                decoration: const InputDecoration(labelText: 'Candidate Email'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: skillsController,
                validator: (value) =>
                    AppValidators.requiredField('Candidate skills', value),
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Candidate Skills (comma separated)',
                ),
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<JobModel>>(
                stream: context.read<JobsProvider>().jobsStream,
                builder: (context, snapshot) {
                  final jobs = snapshot.data ?? const <JobModel>[];
                  final hasJobs = jobs.isNotEmpty;
                  final isLoadingJobs =
                      snapshot.connectionState == ConnectionState.waiting &&
                          !hasJobs;
                  final selectedJobValue = _selectedJobFrom(jobs);

                  return DropdownButtonFormField<JobModel>(
                    key: ValueKey(selectedJobValue?.id ?? jobs.length),
                    initialValue: selectedJobValue,
                    items: jobs
                        .map(
                          (job) => DropdownMenuItem<JobModel>(
                            value: job,
                            child: Text('${job.title} • ${job.company}'),
                          ),
                        )
                        .toList(),
                    onChanged: hasJobs
                        ? (value) {
                            setState(() {
                              selectedJob = value;
                            });
                          }
                        : null,
                    hint: Text(
                      isLoadingJobs
                          ? 'Loading jobs...'
                          : hasJobs
                              ? 'Select a target job'
                              : 'No jobs available',
                    ),
                    validator: (_) {
                      if (hasJobs && selectedJobValue == null) {
                        return 'Target job is required';
                      }

                      if (!hasJobs) {
                        return 'Post a job first to enable this selection';
                      }

                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Target Job',
                      helperText: isLoadingJobs
                          ? 'Loading active jobs...'
                          : hasJobs
                              ? 'Newly posted jobs appear here automatically.'
                              : 'Post a job first, then select it here.',
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickResume,
                icon: const Icon(Icons.attach_file_rounded),
                label: Text(selectedFile?.name ?? 'Choose Resume'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: candidatesProvider.isSubmitting ? null : _submit,
                  child: Text(candidatesProvider.isSubmitting
                      ? 'Uploading...'
                      : 'Upload Candidate'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
