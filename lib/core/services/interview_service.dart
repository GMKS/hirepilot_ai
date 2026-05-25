import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/app_constants.dart';
import '../../models/interview_model.dart';

class InterviewService {
  static const Duration _writeTimeout = Duration(seconds: 10);

  InterviewService({FirebaseFirestore? firestore})
      : firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore firestore;

  Future<void> scheduleInterview(InterviewModel interview) async {
    await firestore
        .collection(AppConstants.interviewsCollection)
        .doc(interview.id)
      .set(interview.toMap())
      .timeout(_writeTimeout);
  }

  Stream<List<InterviewModel>> getInterviews() {
    return firestore
        .collection(AppConstants.interviewsCollection)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map(
            (doc) => InterviewModel.fromMap({
              ...doc.data(),
              'id': doc.id,
            }),
          )
          .toList();
    });
  }
}
