import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/validators.dart';
import '../../models/job_model.dart';
import '../../providers/jobs_provider.dart';

class PostJobScreen extends StatefulWidget {
  const PostJobScreen({
    super.key,
    this.initialJob,
  });

  final JobModel? initialJob;

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final companyController = TextEditingController();
  final experienceController = TextEditingController();
  final skillsController = TextEditingController();

  bool get _isEditing => widget.initialJob != null;

  @override
  void initState() {
    super.initState();
    final initialJob = widget.initialJob;
    if (initialJob == null) {
      return;
    }

    titleController.text = initialJob.title;
    companyController.text = initialJob.company;
    experienceController.text = initialJob.experience;
    skillsController.text = initialJob.skills;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);

    try {
      final job = JobModel(
        id: widget.initialJob?.id ?? const Uuid().v4(),
        title: titleController.text.trim(),
        company: companyController.text.trim(),
        experience: experienceController.text.trim(),
        skills: skillsController.text.trim(),
      );

      await context.read<JobsProvider>().addJob(job);

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(job);
    } catch (error) {
      final message = error is TimeoutException
          ? 'Saving the job timed out. Check the Firebase connection and try again.'
          : 'Unable to save the job right now. Please try again.';

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
          ),
        );
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    companyController.dispose();
    experienceController.dispose();
    skillsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JobsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Job' : 'Post Job')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: titleController,
                validator: (value) =>
                    AppValidators.requiredField('Job title', value),
                decoration: const InputDecoration(labelText: 'Job Title'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: companyController,
                validator: (value) =>
                    AppValidators.requiredField('Company', value),
                decoration: const InputDecoration(labelText: 'Company'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: experienceController,
                validator: (value) =>
                    AppValidators.requiredField('Experience', value),
                decoration: const InputDecoration(labelText: 'Experience'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: skillsController,
                validator: (value) =>
                    AppValidators.requiredField('Skills', value),
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Skills (comma separated)',
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _isEditing
                    ? 'Changes save to the Firestore jobs workspace and update the Jobs list immediately.'
                    : 'New jobs save to the Firestore jobs workspace and appear in the Jobs screen and Target Job dropdowns.',
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: provider.isSubmitting ? null : _submit,
                  child: Text(
                    provider.isSubmitting
                        ? 'Saving...'
                        : _isEditing
                            ? 'Update Job'
                            : 'Create Job',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
