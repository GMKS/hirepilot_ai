import os
from collections import Counter
from pathlib import Path
from typing import List

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from dotenv import load_dotenv

load_dotenv(Path(__file__).with_name('.env'))

app = FastAPI(
    title='HirePilot AI Backend',
    version='1.0.0',
    description='Starter API for resume analysis and future recruitment workflows.',
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=['*'],
    allow_credentials=True,
    allow_methods=['*'],
    allow_headers=['*'],
)


class ResumeRequest(BaseModel):
    resume_text: str = Field(..., min_length=10)
    job_description: str = Field(..., min_length=10)


class ResumeResponse(BaseModel):
    match_score: int
    recommendation: str
    strengths: List[str]
    weaknesses: List[str]


class RecruiterChatRequest(BaseModel):
    prompt: str = Field(..., min_length=10)


class RecruiterChatResponse(BaseModel):
    reply: str
    action_items: List[str]


class OutreachDraftRequest(BaseModel):
    candidate_name: str = Field(..., min_length=2)
    role: str = Field(..., min_length=2)
    company: str = Field(..., min_length=2)
    channel: str = Field(..., min_length=2)
    match_score: int = Field(..., ge=0, le=100)


class OutreachDraftResponse(BaseModel):
    channel: str
    subject: str
    body: str


class MeetingPlanRequest(BaseModel):
    candidate_name: str = Field(..., min_length=2)
    role: str = Field(..., min_length=2)
    meeting_type: str = Field(..., min_length=2)
    timezone: str = Field(..., min_length=2)


class MeetingPlanResponse(BaseModel):
    title: str
    platform: str
    join_hint: str
    agenda: List[str]


class ResumeRiskRequest(BaseModel):
    resume_text: str = Field(..., min_length=10)


class ResumeRiskResponse(BaseModel):
    risk_score: int
    recommendation: str
    signals: List[str]


class IntegrationStatusItem(BaseModel):
    name: str
    provider: str
    configured: bool
    summary: str


class IntegrationStatusResponse(BaseModel):
    integrations: List[IntegrationStatusItem]


@app.get('/health')
def health_check():
    return {'status': 'ok'}


@app.post('/analyze-resume', response_model=ResumeResponse)
def analyze_resume(data: ResumeRequest):
    resume_tokens = _extract_keywords(data.resume_text)
    jd_tokens = _extract_keywords(data.job_description)

    if not jd_tokens:
        raise HTTPException(status_code=400, detail='Job description must contain keywords.')

    overlap = [token for token in jd_tokens if token in resume_tokens]
    match_score = round((len(overlap) / len(jd_tokens)) * 100)

    missing = [token for token in jd_tokens if token not in resume_tokens]
    strengths = [
        f'Candidate mentions {token}'
        for token, _ in Counter(overlap).most_common(3)
    ] or ['Resume contains relevant experience for the role.']
    weaknesses = [
        f'Missing emphasis on {token}'
        for token in missing[:3]
    ]

    if match_score >= 75:
        recommendation = 'Strong Candidate'
    elif match_score >= 50:
        recommendation = 'Potential Fit'
    else:
        recommendation = 'Needs Review'

    return ResumeResponse(
        match_score=match_score,
        recommendation=recommendation,
        strengths=strengths,
        weaknesses=weaknesses,
    )


@app.post('/assistant/recruiter-chat', response_model=RecruiterChatResponse)
def recruiter_chat(data: RecruiterChatRequest):
    keywords = _extract_keywords(data.prompt)
    top_terms = ', '.join(keywords[:3]) if keywords else 'the current role requirements'
    return RecruiterChatResponse(
        reply=(
            f'Prioritize candidates who show measurable ownership around {top_terms}. '
            'Review match score, recent resume analysis, and interview readiness together '
            'before sending outreach.'
        ),
        action_items=[
            'Filter candidates with 70%+ match score and recent activity.',
            'Send a personalized outreach draft to shortlisted profiles.',
            'Schedule recruiter screens for candidates with strong AI recommendations.',
        ],
    )


@app.post('/automation/outreach-draft', response_model=OutreachDraftResponse)
def generate_outreach_draft(data: OutreachDraftRequest):
    tone = 'concise and high-trust' if data.channel.lower() == 'whatsapp' else 'warm and consultative'
    subject = f'{data.role} opportunity with {data.company}'
    body = (
        f'Hi {data.candidate_name},\n\n'
        f'I am reaching out about a {data.role} role with {data.company}. '
        f'Your current fit score is {data.match_score}%, and your profile stood out for this search. '
        f'This draft is optimized for a {tone} tone so the recruiter can send it directly.\n\n'
        'If you are open to a short conversation this week, I can share the hiring plan and next steps.'
    )
    return OutreachDraftResponse(
        channel=data.channel.lower(),
        subject=subject,
        body=body,
    )


@app.post('/integrations/meeting-plan', response_model=MeetingPlanResponse)
def build_meeting_plan(data: MeetingPlanRequest):
    platform = 'Google Meet' if 'voice' not in data.meeting_type.lower() else 'Zoom Phone'
    return MeetingPlanResponse(
        title=f'{data.meeting_type}: {data.candidate_name} for {data.role}',
        platform=platform,
        join_hint=(
            f'Schedule the meeting in {data.timezone} and attach the role scorecard. '
            f'Use {platform} until direct API credentials are connected.'
        ),
        agenda=[
            'Review role priorities and recent project ownership.',
            'Validate technical depth against the required stack.',
            'Confirm availability, notice period, and compensation alignment.',
        ],
    )


@app.post('/analysis/fake-resume-check', response_model=ResumeRiskResponse)
def fake_resume_check(data: ResumeRiskRequest):
    tokens = _extract_keywords(data.resume_text)
    duplicate_terms = [token for token, count in Counter(tokens).items() if count > 3][:3]
    signals = []
    risk_score = 18

    if duplicate_terms:
        risk_score += 22
        signals.append(f'Repeated emphasis on {", ".join(duplicate_terms)} may need verification.')
    if 'expert' in tokens and 'intern' in tokens:
        risk_score += 28
        signals.append('Mixed seniority signals detected across the resume text.')
    if len(tokens) < 25:
        risk_score += 15
        signals.append('Resume text is brief and should be validated with supporting details.')

    if not signals:
        signals.append('No obvious credibility red flags detected in the excerpt provided.')

    recommendation = 'Low risk' if risk_score < 35 else 'Needs verification' if risk_score < 65 else 'High risk - verify manually'
    return ResumeRiskResponse(
        risk_score=min(risk_score, 100),
        recommendation=recommendation,
        signals=signals,
    )


@app.get('/integrations/status', response_model=IntegrationStatusResponse)
def integrations_status():
    integrations = [
        _integration_status('LinkedIn Jobs API', 'LinkedIn', 'LINKEDIN_API_KEY'),
        _integration_status('Zoom Meetings', 'Zoom', 'ZOOM_API_KEY'),
        _integration_status('Google Meet Scheduler', 'Google', 'GOOGLE_MEET_API_KEY'),
        _integration_status('WhatsApp Outreach', 'Meta', 'WHATSAPP_API_KEY'),
        _integration_status('OpenAI Copilot', 'OpenAI', 'OPENAI_API_KEY'),
        _integration_status('Gemini Copilot', 'Google', 'GEMINI_API_KEY'),
    ]
    return IntegrationStatusResponse(integrations=integrations)


def _extract_keywords(text: str) -> List[str]:
    ignored = {
        'with',
        'that',
        'this',
        'from',
        'have',
        'your',
        'will',
        'need',
        'role',
        'team',
        'work',
        'years',
        'year',
        'the',
        'and',
        'for',
        'you',
        'our',
        'are',
        'job',
    }
    normalized = text.replace('/', ' ').replace(',', ' ').replace('.', ' ').lower()
    return [
        token.strip()
        for token in normalized.split()
        if len(token.strip()) > 2 and token.strip() not in ignored
    ]


def _integration_status(name: str, provider: str, env_key: str) -> IntegrationStatusItem:
    configured = bool(os.getenv(env_key))
    summary = (
        f'{env_key} detected and ready for direct API calls.'
        if configured
        else f'{env_key} is not configured yet; the UI will run in guided fallback mode.'
    )
    return IntegrationStatusItem(
        name=name,
        provider=provider,
        configured=configured,
        summary=summary,
    )