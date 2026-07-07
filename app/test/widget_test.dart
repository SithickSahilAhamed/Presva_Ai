import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:presva_app/features/auth/presentation/splash_screen.dart';

void main() {
  testWidgets('SplashScreen renders the PRESVA title', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    expect(find.text('PRESVA'), findsOneWidget);
  });
}
