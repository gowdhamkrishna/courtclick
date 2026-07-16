import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:courtclick/main.dart';
import 'package:courtclick/features/dashboard/dashboard_screen.dart';

void main() {
  testWidgets('renders eSign dashboard and verifies main header', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: CourtClickApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('eSign'), findsOneWidget);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });
}
