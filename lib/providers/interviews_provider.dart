import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/services/interview_service.dart';
import '../core/services/notification_service.dart';
import '../models/interview_model.dart';

class InterviewsProvider extends ChangeNotifier {
  static const Duration _notificationTimeout = Duration(seconds: 10);

  InterviewsProvider({InterviewService? interviewService})
      : _interviewService = interviewService ?? InterviewService(),
        _notificationService = NotificationService();

  final InterviewService _interviewService;
  final NotificationService _notificationService;

  bool isSubmitting = false;

  Stream<List<InterviewModel>> get interviewsStream =>
      _interviewService.getInterviews();

  Future<void> scheduleInterview(InterviewModel interview) async {
    isSubmitting = true;
    notifyListeners();

    try {
      await _interviewService.scheduleInterview(interview);
      unawaited(
        _notificationService
            .createNotification(
              title: 'Interview scheduled',
              body:
                  'Interview ${interview.id.substring(0, 6)} is booked for ${interview.scheduledAt}.',
              type: 'interview',
              relatedId: interview.id,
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
