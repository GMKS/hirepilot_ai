import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/validators.dart';
import '../../models/candidate_model.dart';
import '../../models/interview_model.dart';
import '../../models/job_model.dart';
import '../../providers/candidates_provider.dart';
import '../../providers/interviews_provider.dart';
import '../../providers/jobs_provider.dart';

class ScheduleInterviewScreen extends StatefulWidget {
  const ScheduleInterviewScreen({super.key});

  @override
  State<ScheduleInterviewScreen> createState() =>
      _ScheduleInterviewScreenState();
}

class _ScheduleInterviewScreenState extends State<ScheduleInterviewScreen> {
  final notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  DateTime? selectedDateTime;
  String selectedMode = 'Video';
  CandidateModel? selectedCandidate;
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

  CandidateModel? _selectedCandidateFrom(List<CandidateModel> candidates) {
    final currentCandidateId = selectedCandidate?.id;
    if (currentCandidateId == null) {
      return null;
    }

    for (final candidate in candidates) {
      if (candidate.id == currentCandidateId) {
        return candidate;
      }
    }

    return null;
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) {
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time == null) {
      return;
    }

    setState(() {
      selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedJob == null || selectedCandidate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select both a job and a candidate before scheduling.'),
        ),
      );
      return;
    }

    if (selectedDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select an interview date and time before scheduling.'),
        ),
      );
      return;
    }

    try {
      await context.read<InterviewsProvider>().scheduleInterview(
            InterviewModel(
              id: const Uuid().v4(),
              jobId: selectedJob!.id,
              candidateId: selectedCandidate!.id,
              scheduledAt: selectedDateTime!,
              mode: selectedMode,
              status: 'Scheduled',
              notes: notesController.text.trim(),
            ),
          );
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Unable to schedule the interview right now. Please try again.'),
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
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InterviewsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Interview')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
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
                            child: Text(job.title),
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
                              ? 'Select a job'
                              : 'No jobs available',
                    ),
                    validator: (_) {
                      if (hasJobs && selectedJobValue == null) {
                        return 'Job is required';
                      }

                      if (!hasJobs) {
                        return 'Post a job before scheduling interviews';
                      }

                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Job',
                      helperText: isLoadingJobs
                          ? 'Loading active jobs...'
                          : hasJobs
                              ? 'Choose the job tied to this interview.'
                              : 'Jobs are loaded from your posted openings.',
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<CandidateModel>>(
                stream: context.read<CandidatesProvider>().candidatesStream,
                builder: (context, snapshot) {
                  final candidates = snapshot.data ?? const <CandidateModel>[];
                  final hasCandidates = candidates.isNotEmpty;
                  final isLoadingCandidates =
                      snapshot.connectionState == ConnectionState.waiting &&
                          !hasCandidates;
                  final selectedCandidateValue =
                      _selectedCandidateFrom(candidates);

                  return DropdownButtonFormField<CandidateModel>(
                    key: ValueKey(
                      selectedCandidateValue?.id ?? candidates.length,
                    ),
                    initialValue: selectedCandidateValue,
                    items: candidates
                        .map(
                          (candidate) => DropdownMenuItem<CandidateModel>(
                            value: candidate,
                            child: Text(candidate.name),
                          ),
                        )
                        .toList(),
                    onChanged: hasCandidates
                        ? (value) {
                            setState(() {
                              selectedCandidate = value;
                            });
                          }
                        : null,
                    hint: Text(
                      isLoadingCandidates
                          ? 'Loading candidates...'
                          : hasCandidates
                              ? 'Select a candidate'
                              : 'No candidates available',
                    ),
                    validator: (_) {
                      if (hasCandidates && selectedCandidateValue == null) {
                        return 'Candidate is required';
                      }

                      if (!hasCandidates) {
                        return 'Upload a candidate before scheduling interviews';
                      }

                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Candidate',
                      helperText: isLoadingCandidates
                          ? 'Loading candidates...'
                          : hasCandidates
                              ? 'Choose the candidate for this interview.'
                              : 'Candidates are loaded from uploaded resumes.',
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedMode,
                items: const [
                  DropdownMenuItem(value: 'Video', child: Text('Video')),
                  DropdownMenuItem(value: 'Phone', child: Text('Phone')),
                  DropdownMenuItem(value: 'Onsite', child: Text('Onsite')),
                ],
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  setState(() {
                    selectedMode = value;
                  });
                },
                decoration: const InputDecoration(labelText: 'Interview Mode'),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickDateTime,
                icon: const Icon(Icons.schedule_rounded),
                label: Text(
                  selectedDateTime == null
                      ? 'Select Date & Time'
                      : selectedDateTime.toString(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: notesController,
                validator: (value) =>
                    AppValidators.requiredField('Interview notes', value),
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: provider.isSubmitting ? null : _submit,
                child: Text(provider.isSubmitting
                    ? 'Scheduling...'
                    : 'Schedule Interview'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
