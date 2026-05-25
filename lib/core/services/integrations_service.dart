import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/integration_models.dart';
import '../constants/app_constants.dart';

class IntegrationsService {
  IntegrationsService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  Future<RecruiterCopilotModel> askRecruiterCopilot({
    required String prompt,
  }) async {
    final response = await _post('/assistant/recruiter-chat', {
      'prompt': prompt,
    });
    return RecruiterCopilotModel.fromMap(response);
  }

  Future<OutreachDraftModel> generateOutreachDraft({
    required String candidateName,
    required String role,
    required String company,
    required String channel,
    required int matchScore,
  }) async {
    final response = await _post('/automation/outreach-draft', {
      'candidate_name': candidateName,
      'role': role,
      'company': company,
      'channel': channel,
      'match_score': matchScore,
    });
    return OutreachDraftModel.fromMap(response);
  }

  Future<MeetingPlanModel> buildMeetingPlan({
    required String candidateName,
    required String role,
    required String meetingType,
    required String timezone,
  }) async {
    final response = await _post('/integrations/meeting-plan', {
      'candidate_name': candidateName,
      'role': role,
      'meeting_type': meetingType,
      'timezone': timezone,
    });
    return MeetingPlanModel.fromMap(response);
  }

  Future<ResumeRiskModel> inspectResumeRisk({
    required String resumeText,
  }) async {
    final response = await _post('/analysis/fake-resume-check', {
      'resume_text': resumeText,
    });
    return ResumeRiskModel.fromMap(response);
  }

  Future<List<IntegrationStatusModel>> fetchIntegrationStatus() async {
    final response = await _get('/integrations/status');
    final items = response['integrations'] as List<dynamic>? ?? const [];
    return items
        .map((item) =>
            IntegrationStatusModel.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final response =
        await _client.get(Uri.parse('${AppConstants.apiBaseUrl}$path'));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Request failed: ${response.statusCode}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.post(
      Uri.parse('${AppConstants.apiBaseUrl}$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Request failed: ${response.statusCode}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
