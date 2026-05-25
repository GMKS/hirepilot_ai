import 'package:cloud_firestore/cloud_firestore.dart';

class AnalyticsSnapshotModel {
  const AnalyticsSnapshotModel({
    required this.id,
    required this.userId,
    required this.openJobs,
    required this.candidates,
    required this.interviews,
    required this.averageMatch,
    required this.screeningCandidates,
    required this.scheduledInterviews,
    required this.recommendation,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final int openJobs;
  final int candidates;
  final int interviews;
  final int averageMatch;
  final int screeningCandidates;
  final int scheduledInterviews;
  final String recommendation;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'openJobs': openJobs,
      'candidates': candidates,
      'interviews': interviews,
      'averageMatch': averageMatch,
      'screeningCandidates': screeningCandidates,
      'scheduledInterviews': scheduledInterviews,
      'recommendation': recommendation,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory AnalyticsSnapshotModel.fromMap(Map<String, dynamic> map) {
    final createdAtValue = map['createdAt'];
    return AnalyticsSnapshotModel(
      id: map['id']?.toString() ?? '',
      userId: map['userId']?.toString() ?? '',
      openJobs: (map['openJobs'] as num?)?.toInt() ?? 0,
      candidates: (map['candidates'] as num?)?.toInt() ?? 0,
      interviews: (map['interviews'] as num?)?.toInt() ?? 0,
      averageMatch: (map['averageMatch'] as num?)?.toInt() ?? 0,
      screeningCandidates: (map['screeningCandidates'] as num?)?.toInt() ?? 0,
      scheduledInterviews: (map['scheduledInterviews'] as num?)?.toInt() ?? 0,
      recommendation: map['recommendation']?.toString() ?? 'No analysis yet',
      createdAt: createdAtValue is Timestamp
          ? createdAtValue.toDate()
          : DateTime.tryParse(createdAtValue?.toString() ?? '') ??
              DateTime.now(),
    );
  }
}
