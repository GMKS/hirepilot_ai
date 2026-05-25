import 'package:cloud_firestore/cloud_firestore.dart';

class InterviewModel {
  const InterviewModel({
    required this.id,
    required this.jobId,
    required this.candidateId,
    required this.scheduledAt,
    required this.mode,
    required this.status,
    required this.notes,
  });

  final String id;
  final String jobId;
  final String candidateId;
  final DateTime scheduledAt;
  final String mode;
  final String status;
  final String notes;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'jobId': jobId,
      'candidateId': candidateId,
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'mode': mode,
      'status': status,
      'notes': notes,
    };
  }

  factory InterviewModel.fromMap(Map<String, dynamic> map) {
    final scheduledValue = map['scheduledAt'];
    return InterviewModel(
      id: map['id']?.toString() ?? '',
      jobId: map['jobId']?.toString() ?? '',
      candidateId: map['candidateId']?.toString() ?? '',
      scheduledAt: scheduledValue is Timestamp
          ? scheduledValue.toDate()
          : DateTime.tryParse(scheduledValue?.toString() ?? '') ??
              DateTime.now(),
      mode: map['mode']?.toString() ?? 'Video',
      status: map['status']?.toString() ?? 'Scheduled',
      notes: map['notes']?.toString() ?? '',
    );
  }
}
