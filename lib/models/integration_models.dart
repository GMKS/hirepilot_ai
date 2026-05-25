class RecruiterCopilotModel {
  const RecruiterCopilotModel({
    required this.reply,
    required this.actionItems,
  });

  final String reply;
  final List<String> actionItems;

  factory RecruiterCopilotModel.fromMap(Map<String, dynamic> map) {
    return RecruiterCopilotModel(
      reply: map['reply']?.toString() ?? '',
      actionItems: (map['action_items'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }
}

class OutreachDraftModel {
  const OutreachDraftModel({
    required this.channel,
    required this.subject,
    required this.body,
  });

  final String channel;
  final String subject;
  final String body;

  factory OutreachDraftModel.fromMap(Map<String, dynamic> map) {
    return OutreachDraftModel(
      channel: map['channel']?.toString() ?? 'email',
      subject: map['subject']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
    );
  }
}

class MeetingPlanModel {
  const MeetingPlanModel({
    required this.title,
    required this.platform,
    required this.joinHint,
    required this.agenda,
  });

  final String title;
  final String platform;
  final String joinHint;
  final List<String> agenda;

  factory MeetingPlanModel.fromMap(Map<String, dynamic> map) {
    return MeetingPlanModel(
      title: map['title']?.toString() ?? '',
      platform: map['platform']?.toString() ?? '',
      joinHint: map['join_hint']?.toString() ?? '',
      agenda: (map['agenda'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }
}

class ResumeRiskModel {
  const ResumeRiskModel({
    required this.riskScore,
    required this.recommendation,
    required this.signals,
  });

  final int riskScore;
  final String recommendation;
  final List<String> signals;

  factory ResumeRiskModel.fromMap(Map<String, dynamic> map) {
    return ResumeRiskModel(
      riskScore: (map['risk_score'] as num?)?.toInt() ?? 0,
      recommendation: map['recommendation']?.toString() ?? '',
      signals: (map['signals'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }
}

class IntegrationStatusModel {
  const IntegrationStatusModel({
    required this.name,
    required this.provider,
    required this.configured,
    required this.summary,
  });

  final String name;
  final String provider;
  final bool configured;
  final String summary;

  factory IntegrationStatusModel.fromMap(Map<String, dynamic> map) {
    return IntegrationStatusModel(
      name: map['name']?.toString() ?? '',
      provider: map['provider']?.toString() ?? '',
      configured: map['configured'] as bool? ?? false,
      summary: map['summary']?.toString() ?? '',
    );
  }
}
