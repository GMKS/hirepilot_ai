import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../../models/analytics_snapshot_model.dart';
import '../constants/app_constants.dart';

class AnalyticsService {
  AnalyticsService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    Uuid? uuid,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _uuid = uuid ?? const Uuid();

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final Uuid _uuid;

  Stream<List<AnalyticsSnapshotModel>> getSnapshots() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return const Stream<List<AnalyticsSnapshotModel>>.empty();
    }

    return _firestore
        .collection(AppConstants.analyticsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(12)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AnalyticsSnapshotModel.fromMap(doc.data()))
            .toList());
  }

  Future<void> saveSnapshot({
    required int openJobs,
    required int candidates,
    required int interviews,
    required int averageMatch,
    required int screeningCandidates,
    required int scheduledInterviews,
    required String recommendation,
  }) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return;
    }

    final snapshot = AnalyticsSnapshotModel(
      id: _uuid.v4(),
      userId: userId,
      openJobs: openJobs,
      candidates: candidates,
      interviews: interviews,
      averageMatch: averageMatch,
      screeningCandidates: screeningCandidates,
      scheduledInterviews: scheduledInterviews,
      recommendation: recommendation,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection(AppConstants.analyticsCollection)
        .doc(snapshot.id)
        .set(snapshot.toMap());
  }
}
