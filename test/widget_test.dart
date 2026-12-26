// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:clinic_mobile_app/providers/auth_provider.dart';
import 'package:clinic_mobile_app/screens/splash/splash_screen.dart';

class _UnauthenticatedAuthProvider extends AuthProvider {
  @override
  Future<void> checkAuth() async {}
}

void main() {
  testWidgets('routes unauthenticated users to sign in',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => _UnauthenticatedAuthProvider(),
        child: const MaterialApp(home: SplashScreen()),
      ),
    );

    expect(find.text('Clinic Management'), findsOneWidget);
    expect(find.text('Loading...'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();

    expect(find.text('Welcome Back!'), findsOneWidget);
  });
}
