import 'package:flutter/foundation.dart';

import '../core/services/integrations_service.dart';
import '../models/integration_models.dart';

class IntegrationsProvider extends ChangeNotifier {
  IntegrationsProvider({IntegrationsService? integrationsService})
      : _integrationsService = integrationsService ?? IntegrationsService();

  final IntegrationsService _integrationsService;

  bool isBusy = false;
  String? errorMessage;
  RecruiterCopilotModel? copilotReply;
  OutreachDraftModel? outreachDraft;
  MeetingPlanModel? meetingPlan;
  ResumeRiskModel? resumeRisk;
  List<IntegrationStatusModel> integrationStatus = const [];

  Future<void> loadIntegrationStatus() async {
    await _run(() async {
      integrationStatus = await _integrationsService.fetchIntegrationStatus();
    });
  }

  Future<void> askRecruiterCopilot(String prompt) async {
    await _run(() async {
      copilotReply =
          await _integrationsService.askRecruiterCopilot(prompt: prompt);
    });
  }

  Future<void> generateOutreachDraft({
    required String candidateName,
    required String role,
    required String company,
    required String channel,
    required int matchScore,
  }) async {
    await _run(() async {
      outreachDraft = await _integrationsService.generateOutreachDraft(
        candidateName: candidateName,
        role: role,
        company: company,
        channel: channel,
        matchScore: matchScore,
      );
    });
  }

  Future<void> buildMeetingPlan({
    required String candidateName,
    required String role,
    required String meetingType,
    required String timezone,
  }) async {
    await _run(() async {
      meetingPlan = await _integrationsService.buildMeetingPlan(
        candidateName: candidateName,
        role: role,
        meetingType: meetingType,
        timezone: timezone,
      );
    });
  }

  Future<void> inspectResumeRisk(String resumeText) async {
    await _run(() async {
      resumeRisk = await _integrationsService.inspectResumeRisk(
        resumeText: resumeText,
      );
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    isBusy = true;
    errorMessage = null;
    notifyListeners();

    try {
      await action();
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }
}
