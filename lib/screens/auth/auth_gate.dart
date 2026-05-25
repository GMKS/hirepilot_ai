
- 
+ OPENAI_API_KEY=
+ GEMINI_API_KEY=
+ ZOOM_API_KEY=
+ WHATSAPP_API_KEY=
+ LINKEDIN_API_KEY=
+ GOOGLE_MEET_API_KEY=
+ import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../shell/app_shell.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData) {
          return const AppShell();
        }

        return const LoginScreen();
      },
    );
  }
}
