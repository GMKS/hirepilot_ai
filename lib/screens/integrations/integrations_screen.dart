import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/integrations_provider.dart';

class IntegrationsScreen extends StatefulWidget {
  const IntegrationsScreen({super.key});

  @override
  State<IntegrationsScreen> createState() => _IntegrationsScreenState();
}

class _IntegrationsScreenState extends State<IntegrationsScreen> {
  final _copilotController = TextEditingController();
  final _candidateController = TextEditingController();
  final _roleController = TextEditingController();
  final _companyController = TextEditingController();
  final _matchScoreController = TextEditingController(text: '82');
  final _meetingCandidateController = TextEditingController();
  final _meetingRoleController = TextEditingController();
  final _timezoneController = TextEditingController(text: 'Asia/Kolkata');
  final _resumeRiskController = TextEditingController();
  String _channel = 'email';
  String _meetingType = 'Recruiter Screen';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<IntegrationsProvider>().loadIntegrationStatus();
    });
  }

  @override
  void dispose() {
    _copilotController.dispose();
    _candidateController.dispose();
    _roleController.dispose();
    _companyController.dispose();
    _matchScoreController.dispose();
    _meetingCandidateController.dispose();
    _meetingRoleController.dispose();
    _timezoneController.dispose();
    _resumeRiskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<IntegrationsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Integrations Lab')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Phase 2 and 3 Workspace',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Run recruiter copilot prompts, generate outreach, draft meeting plans, scan risky resumes, and monitor external API readiness from one place.',
          ),
          if (provider.errorMessage != null) ...[
            const SizedBox(height: 16),
            Text(
              provider.errorMessage!,
              style: const TextStyle(color: Colors.redAccent),
            ),
          ],
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionTitle(
                    title: 'Recruiter Copilot',
                    subtitle:
                        'AI recruiter chatbot for hiring strategy and follow-up suggestions.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _copilotController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Prompt',
                      hintText:
                          'How should I shortlist Flutter candidates for a product role?',
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: provider.isBusy
                        ? null
                        : () => context
                            .read<IntegrationsProvider>()
                            .askRecruiterCopilot(
                                _copilotController.text.trim()),
                    child: const Text('Generate Guidance'),
                  ),
                  if (provider.copilotReply != null) ...[
                    const SizedBox(height: 16),
                    Text(provider.copilotReply!.reply),
                    const SizedBox(height: 12),
                    ...provider.copilotReply!.actionItems.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text('• $item'),
                        )),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionTitle(
                    title: 'Email and WhatsApp Automation',
                    subtitle:
                        'Draft candidate outreach for the channels planned in Phase 2.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _candidateController,
                    decoration:
                        const InputDecoration(labelText: 'Candidate name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _roleController,
                    decoration: const InputDecoration(labelText: 'Role'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _companyController,
                    decoration: const InputDecoration(labelText: 'Company'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _channel,
                          decoration:
                              const InputDecoration(labelText: 'Channel'),
                          items: const [
                            DropdownMenuItem(
                                value: 'email', child: Text('Email')),
                            DropdownMenuItem(
                                value: 'whatsapp', child: Text('WhatsApp')),
                          ],
                          onChanged: (value) =>
                              setState(() => _channel = value ?? 'email'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _matchScoreController,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Match score'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: provider.isBusy
                        ? null
                        : () => context
                            .read<IntegrationsProvider>()
                            .generateOutreachDraft(
                              candidateName: _candidateController.text.trim(),
                              role: _roleController.text.trim(),
                              company: _companyController.text.trim(),
                              channel: _channel,
                              matchScore: int.tryParse(
                                      _matchScoreController.text.trim()) ??
                                  0,
                            ),
                    child: const Text('Create Draft'),
                  ),
                  if (provider.outreachDraft != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      provider.outreachDraft!.subject,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(provider.outreachDraft!.body),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionTitle(
                    title: 'Interview Assistant',
                    subtitle:
                        'Prepare structured meeting plans and platform suggestions.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _meetingCandidateController,
                    decoration:
                        const InputDecoration(labelText: 'Candidate name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _meetingRoleController,
                    decoration: const InputDecoration(labelText: 'Role'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _meetingType,
                          decoration:
                              const InputDecoration(labelText: 'Meeting type'),
                          items: const [
                            DropdownMenuItem(
                                value: 'Recruiter Screen',
                                child: Text('Recruiter Screen')),
                            DropdownMenuItem(
                                value: 'Panel Interview',
                                child: Text('Panel Interview')),
                            DropdownMenuItem(
                                value: 'Voice Screening',
                                child: Text('Voice Screening')),
                          ],
                          onChanged: (value) => setState(
                              () => _meetingType = value ?? 'Recruiter Screen'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _timezoneController,
                          decoration:
                              const InputDecoration(labelText: 'Timezone'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: provider.isBusy
                        ? null
                        : () => context
                            .read<IntegrationsProvider>()
                            .buildMeetingPlan(
                              candidateName:
                                  _meetingCandidateController.text.trim(),
                              role: _meetingRoleController.text.trim(),
                              meetingType: _meetingType,
                              timezone: _timezoneController.text.trim(),
                            ),
                    child: const Text('Plan Interview'),
                  ),
                  if (provider.meetingPlan != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      provider.meetingPlan!.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text('Platform: ${provider.meetingPlan!.platform}'),
                    const SizedBox(height: 8),
                    Text(provider.meetingPlan!.joinHint),
                    const SizedBox(height: 12),
                    ...provider.meetingPlan!.agenda.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text('• $item'),
                        )),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionTitle(
                    title: 'Fake Resume Detection',
                    subtitle:
                        'Run a quick credibility scan before advancing candidates.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _resumeRiskController,
                    minLines: 3,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: 'Resume excerpt',
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: provider.isBusy
                        ? null
                        : () => context
                            .read<IntegrationsProvider>()
                            .inspectResumeRisk(
                                _resumeRiskController.text.trim()),
                    child: const Text('Scan Resume'),
                  ),
                  if (provider.resumeRisk != null) ...[
                    const SizedBox(height: 16),
                    Text('Risk score: ${provider.resumeRisk!.riskScore}%'),
                    const SizedBox(height: 8),
                    Text(provider.resumeRisk!.recommendation),
                    const SizedBox(height: 12),
                    ...provider.resumeRisk!.signals.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text('• $item'),
                        )),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionTitle(
                    title: 'External API Readiness',
                    subtitle:
                        'Monitor LinkedIn, Zoom, Meet, WhatsApp, OpenAI, and Gemini connectors.',
                  ),
                  const SizedBox(height: 16),
                  if (provider.integrationStatus.isEmpty)
                    const Text('No integration status available yet.')
                  else
                    ...provider.integrationStatus.map(
                      (item) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          item.configured
                              ? Icons.check_circle_rounded
                              : Icons.pending_outlined,
                          color: item.configured ? Colors.green : Colors.orange,
                        ),
                        title: Text(item.name),
                        subtitle: Text(item.summary),
                        trailing: Text(item.provider),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 6),
        Text(subtitle),
      ],
    );
  }
}
