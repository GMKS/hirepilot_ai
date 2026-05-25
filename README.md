# HirePilot AI

HirePilot AI is a Flutter + Firebase recruitment starter with a FastAPI resume analysis service. The current baseline covers recruiter auth, a modern dashboard, job posting, resume upload, candidate matching, AI resume analysis, interview scheduling, Firestore rules, and starter deployment notes.

## Project Structure

```text
hirepilot_ai/
├── backend/
│   ├── main.py
│   └── requirements.txt
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   ├── services/
│   │   ├── theme/
│   │   └── utils/
│   ├── models/
│   ├── providers/
│   ├── screens/
│   │   ├── auth/
│   │   ├── candidates/
│   │   ├── dashboard/
│   │   ├── interviews/
│   │   ├── jobs/
│   │   └── settings/
│   ├── widgets/
│   ├── firebase_options.dart
│   └── main.dart
├── firestore.rules
├── pubspec.yaml
└── README.md
```

## Implemented Starter Features

- Firebase app bootstrap with a `firebase_options.dart` placeholder
- Email/password login and registration starter flow
- Recruiter dashboard with module navigation
- Job posting and live job listing from Firestore
- Resume upload to Firebase Storage and candidate storage in Firestore
- Skill-based candidate matching
- FastAPI-based resume analysis endpoint and Flutter API client
- Interview scheduling and Firestore-backed interview list
- Settings surface for future notification and automation controls

## Flutter Setup

1. Install Flutter and run `flutter doctor`.
2. Install project dependencies:

```bash
flutter pub get
```

3. Configure Firebase for your own project:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

4. Replace the placeholder values in `lib/firebase_options.dart` with the generated file from FlutterFire.
5. In Firebase Console, enable:
	- Authentication
	- Firestore Database
	- Firebase Storage
	- Firebase Cloud Messaging
6. Apply Firestore rules from `firestore.rules`.
7. Run the Flutter app:

```bash
flutter run
```

## Backend Setup

1. Create a virtual environment if you use one.
2. Install the backend dependencies:

```bash
cd backend
pip install -r requirements.txt
```

Optional: create a `backend/.env` file from the example and add your live keys:

```bash
copy .env.example .env
```

3. Start the FastAPI server:

```bash
uvicorn main:app --reload
```

4. Verify the service:
	- `GET /health`
	- `POST /analyze-resume`
	- `GET /docs`

### Integration Environment Variables

Add these to `backend/.env` to enable live integration status instead of fallback mode:

```env
OPENAI_API_KEY=your_openai_key
GEMINI_API_KEY=your_gemini_key
ZOOM_API_KEY=your_zoom_key
WHATSAPP_API_KEY=your_whatsapp_key
LINKEDIN_API_KEY=your_linkedin_key
GOOGLE_MEET_API_KEY=your_google_meet_key
```

For Flutter local development, the backend URL defaults to `http://127.0.0.1:8000` on web and `http://10.0.2.2:8000` on Android emulator. You can override it with:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000
flutter run -d android --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

## Firestore Collections

- `users`
- `jobs`
- `candidates`
- `applications`
- `interviews`
- `messages`
- `notifications`
- `resume_analysis`

## Deployment

### Flutter Web

```bash
flutter build web
firebase deploy
```

### Android APK

```bash
flutter build apk
```

## Phase 2 Ideas

- AI chatbot recruiter
- WhatsApp integration
- Email automation
- Candidate notifications
- Recruiter analytics

## Phase 3 Ideas

- Voice AI screening
- AI interview assistant
- Video interview analysis
- Fake resume detection
- Global talent marketplace