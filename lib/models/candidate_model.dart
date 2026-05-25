import 'package:cloud_firestore/cloud_firestore.dart';

class CandidateModel {
  const CandidateModel({
    required this.id,
    required this.name,
    required this.email,
    required this.skills,
    required this.resumeUrl,
    required this.appliedJobId,
    required this.matchScore,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String skills;
  final String resumeUrl;
  final String appliedJobId;
  final int matchScore;
  final String status;
  final DateTime createdAt;

  CandidateModel copyWith({
    String? resumeUrl,
    int? matchScore,
  }) {
    return CandidateModel(
      id: id,
      name: name,
      email: email,
      skills: skills,
      resumeUrl: resumeUrl ?? this.resumeUrl,
      appliedJobId: appliedJobId,
      matchScore: matchScore ?? this.matchScore,
      status: status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'skills': skills,
      'resumeUrl': resumeUrl,
      'appliedJobId': appliedJobId,
      'matchScore': matchScore,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory CandidateModel.fromMap(Map<String, dynamic> map) {
    final createdAtValue = map['createdAt'];
    return CandidateModel(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      skills: map['skills']?.toString() ?? '',
      resumeUrl: map['resumeUrl']?.toString() ?? '',
      appliedJobId: map['appliedJobId']?.toString() ?? '',
      matchScore: (map['matchScore'] as num?)?.toInt() ?? 0,
      status: map['status']?.toString() ?? 'New',
      createdAt: createdAtValue is Timestamp
          ? createdAtValue.toDate()
          : DateTime.tryParse(createdAtValue?.toString() ?? '') ??
              DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is CandidateModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
