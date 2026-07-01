import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_fryer_app/presentation/widgets/monitoring/state_badge.dart';

void main() {
  testWidgets('state badge renders device state', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StateBadge(state: 'WAITING_CONFIRMATION'),
        ),
      ),
    );

    expect(find.text('WAITING_CONFIRMATION'), findsOneWidget);
  });
}
