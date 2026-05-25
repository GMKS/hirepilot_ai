import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/app_constants.dart';
import '../../models/job_model.dart';

class JobService {
  static const Duration _writeTimeout = Duration(seconds: 10);

  JobService({FirebaseFirestore? firestore})
      : firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore firestore;

  Future<void> addJob(JobModel job) async {
    await firestore
        .collection(AppConstants.jobsCollection)
        .doc(job.id)
      .set(job.toMap())
      .timeout(_writeTimeout);
  }

  Stream<List<JobModel>> getJobs() {
    return firestore
        .collection(AppConstants.jobsCollection)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map(
            (doc) => JobModel.fromMap({
              ...doc.data(),
              'id': doc.id,
            }),
          )
          .toList();
    });
  }
}
