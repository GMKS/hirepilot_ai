import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../core/services/candidate_service.dart';
import '../core/services/notification_service.dart';
import '../models/candidate_model.dart';

class CandidatesProvider extends ChangeNotifier {
  static const Duration _notificationTimeout = Duration(seconds: 10);

  CandidatesProvider({CandidateService? candidateService})
      : _candidateService = candidateService ?? CandidateService(),
        _notificationService = NotificationService();

  final CandidateService _candidateService;
  final NotificationService _notificationService;

  bool isSubmitting = false;
  String? errorMessage;

  Stream<List<CandidateModel>> get candidatesStream =>
      _candidateService.getCandidates();

  Future<void> addCandidate({
    required CandidateModel candidate,
    required String fileName,
    required Uint8List resumeBytes,
  }) async {
    isSubmitting = true;
    errorMessage = null;
    notifyListeners();

    try {
      final resumeUrl = await _candidateService.uploadResume(
        candidateId: candidate.id,
        fileName: fileName,
        bytes: resumeBytes,
      );
      await _candidateService.addCandidate(
        candidate.copyWith(resumeUrl: resumeUrl),
      );
      unawaited(
        _notificationService
            .createNotification(
              title: 'Candidate uploaded',
              body: '${candidate.name} has been added to screening for review.',
              type: 'candidate',
              relatedId: candidate.id,
            )
            .timeout(_notificationTimeout)
            .catchError((_) {}),
      );
    } on TimeoutException {
      errorMessage =
          'Resume upload timed out. Firebase Storage may not be set up yet, or the network is unavailable.';
      rethrow;
    } on FirebaseException catch (error) {
      errorMessage = _mapFirebaseError(error);
      rethrow;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  String _mapFirebaseError(FirebaseException error) {
    if (error.plugin == 'firebase_storage') {
      switch (error.code) {
        case 'permission-denied':
          return 'Resume upload is blocked by Firebase Storage rules. Sign in and deploy storage rules before uploading.';
        case 'object-not-found':
        case 'bucket-not-found':
          return 'Firebase Storage is not configured for this project yet.';
        case 'unauthenticated':
          return 'Sign in before uploading a resume.';
        default:
          final message = error.message ?? '';
          if (message.contains('CORS')) {
            return 'Firebase Storage rejected the web upload request. Configure the Storage bucket for this project and try again.';
          }
          return 'Resume upload failed in Firebase Storage. ${error.message ?? 'Check the Storage setup and try again.'}';
      }
    }

    if (error.plugin == 'cloud_firestore') {
      return 'Candidate details could not be saved to Firestore after the file upload.';
    }

    return error.message ?? 'Candidate upload failed. Please try again.';
  }
}
