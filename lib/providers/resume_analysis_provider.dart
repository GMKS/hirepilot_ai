import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/services/notification_service.dart';
import '../core/services/resume_analysis_service.dart';
import '../models/resume_analysis_model.dart';

class ResumeAnalysisProvider extends ChangeNotifier {
  ResumeAnalysisProvider({ResumeAnalysisService? resumeAnalysisService})
      : _resumeAnalysisService =
            resumeAnalysisService ?? ResumeAnalysisService(),
        _notificationService = NotificationService();

  final ResumeAnalysisService _resumeAnalysisService;
  final NotificationService _notificationService;

  bool isLoading = false;
  String? errorMessage;
  ResumeAnalysisModel? result;

  Future<void> analyzeResume({
    required String resumeText,
    required String jobDescription,
  }) async {
    if (resumeText.isEmpty || jobDescription.isEmpty) {
      errorMessage = 'Enter both the resume text and the job description.';
      notifyListeners();
      return;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final analysis = await _resumeAnalysisService.analyzeResume(
        resumeText: resumeText,
        jobDescription: jobDescription,
      );
      result = analysis;
    } catch (error) {
      result = null;
      errorMessage = _formatAnalysisError(error);
    } finally {
      isLoading = false;
      notifyListeners();
    }

    final completedResult = result;
    if (completedResult == null) {
      return;
    }

    unawaited(
      _persistAnalysis(
        resumeText: resumeText,
        jobDescription: jobDescription,
        result: completedResult,
      ),
    );
  }

  Future<void> _persistAnalysis({
    required String resumeText,
    required String jobDescription,
    required ResumeAnalysisModel result,
  }) async {
    try {
      await _resumeAnalysisService.saveAnalysis(
        resumeText: resumeText,
        jobDescription: jobDescription,
        result: result,
      );
      await _notificationService.createNotification(
        title: 'Resume analysis completed',
        body:
            'AI analysis returned ${result.matchScore}% match with ${result.recommendation}.',
        type: 'analysis',
      ).timeout(const Duration(seconds: 10));
    } catch (_) {
      errorMessage =
          'Analysis completed, but saving the history entry timed out. You can still review the result on this screen.';
      notifyListeners();
    }
  }

  String _formatAnalysisError(Object error) {
    if (error is TimeoutException) {
      return 'Resume analysis timed out. Check that the backend is running and try again.';
    }

    final message = error.toString();
    if (message.contains('422')) {
      return 'Enter a fuller resume and job description before analyzing.';
    }

    if (message.contains('Failed host lookup') ||
        message.contains('Connection refused')) {
      return 'Could not reach the resume analysis backend. Start the local API and try again.';
    }

    return 'Resume analysis failed. Please try again.';
  }
}
