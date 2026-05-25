import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hirepilot_ai/widgets/dashboard_feature_card.dart';

void main() {
  testWidgets('dashboard feature card renders module copy',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DashboardFeatureCard(
            title: 'Jobs',
            subtitle: 'Post and track active openings',
            icon: Icons.work_outline_rounded,
            accent: Colors.indigo,
            isStatic: true,
          ),
        ),
      ),
    );

    expect(find.text('Jobs'), findsOneWidget);
    expect(find.text('Post and track active openings'), findsOneWidget);
  });
}
