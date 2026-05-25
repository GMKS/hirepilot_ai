import 'package:flutter/foundation.dart';

class AppConstants {
  static const String appName = 'HirePilot AI';
  static const String _apiBaseUrlOverride = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static String get apiBaseUrl {
    if (_apiBaseUrlOverride.isNotEmpty) {
      return _apiBaseUrlOverride;
    }

    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:8000';
      default:
        return 'http://127.0.0.1:8000';
    }
  }

  static const String usersCollection = 'users';
  static const String jobsCollection = 'jobs';
  static const String candidatesCollection = 'candidates';
  static const String applicationsCollection = 'applications';
  static const String interviewsCollection = 'interviews';
  static const String messagesCollection = 'messages';
  static const String notificationsCollection = 'notifications';
  static const String resumeAnalysisCollection = 'resume_analysis';
  static const String analyticsCollection = 'analytics_snapshots';
}
