import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import '../constants/app_constants.dart';
import '../../models/resume_analysis_model.dart';

class ResumeAnalysisService {
  static const Duration _analysisTimeout = Duration(seconds: 15);
  static const Duration _saveTimeout = Duration(seconds: 10);

  ResumeAnalysisService({
    http.Client? client,
    FirebaseFirestore? firestore,
  })  : _client = client ?? http.Client(),
        _firestore = firestore ?? FirebaseFirestore.instance;

  final http.Client _client;
  final FirebaseFirestore _firestore;

  Future<ResumeAnalysisModel> analyzeResume({
    required String resumeText,
    required String jobDescription,
  }) async {
    final response = await _client.post(
      Uri.parse('${AppConstants.apiBaseUrl}/analyze-resume'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'resume_text': resumeText,
        'job_description': jobDescription,
      }),
    ).timeout(_analysisTimeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Resume analysis failed: ${response.statusCode}');
    }

    return ResumeAnalysisModel.fromMap(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> saveAnalysis({
    required String resumeText,
    required String jobDescription,
    required ResumeAnalysisModel result,
  }) {
    return _firestore
        .collection(AppConstants.resumeAnalysisCollection)
        .add({
          'resumeText': resumeText,
          'jobDescription': jobDescription,
          'result': result.toMap(),
          'createdAt': Timestamp.fromDate(DateTime.now()),
        })
        .timeout(_saveTimeout);
  }
}
