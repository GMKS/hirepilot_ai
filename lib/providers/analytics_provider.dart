import 'package:flutter/foundation.dart';

import '../core/services/analytics_service.dart';
import '../models/analytics_snapshot_model.dart';

class AnalyticsProvider extends ChangeNotifier {
  AnalyticsProvider({AnalyticsService? analyticsService})
      : _analyticsService = analyticsService ?? AnalyticsService();

  final AnalyticsService _analyticsService;

  bool isSaving = false;

  Stream<List<AnalyticsSnapshotModel>> get snapshotsStream =>
      _analyticsService.getSnapshots();

  Future<void> captureSnapshot({
    required int openJobs,
    required int candidates,
    required int interviews,
    required int averageMatch,
    required int screeningCandidates,
    required int scheduledInterviews,
    required String recommendation,
  }) async {
    isSaving = true;
    notifyListeners();

    try {
      await _analyticsService.saveSnapshot(
        openJobs: openJobs,
        candidates: candidates,
        interviews: interviews,
        averageMatch: averageMatch,
        screeningCandidates: screeningCandidates,
        scheduledInterviews: scheduledInterviews,
        recommendation: recommendation,
      );
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}
