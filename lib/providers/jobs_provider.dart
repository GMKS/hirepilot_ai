import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/services/job_service.dart';
import '../core/services/notification_service.dart';
import '../models/job_model.dart';

class JobsProvider extends ChangeNotifier {
  static const Duration _notificationTimeout = Duration(seconds: 10);

  JobsProvider({
    JobService? jobService,
    NotificationService? notificationService,
  })  : _jobService = jobService ?? JobService(),
        _notificationService = notificationService ?? NotificationService();

  final JobService _jobService;
  final NotificationService _notificationService;

  bool isSubmitting = false;

  Stream<List<JobModel>> get jobsStream => _jobService.getJobs();

  Future<void> addJob(JobModel job) async {
    isSubmitting = true;
    notifyListeners();

    try {
      await _jobService.addJob(job);
      unawaited(
        _notificationService
            .createNotification(
              title: 'New job posted',
              body: '${job.title} at ${job.company} is now live in the workspace.',
              type: 'job',
              relatedId: job.id,
            )
            .timeout(_notificationTimeout)
            .catchError((_) {}),
      );
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }
}
