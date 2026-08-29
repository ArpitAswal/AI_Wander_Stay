import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wander_stay/shared/widgets/empty_state_view.dart';

void main() {
  testWidgets('EmptyStateView renders title, subtitle, and executes CTA action',
      (WidgetTester tester) async {
    bool actionTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyStateView(
            title: 'No Stays Found',
            subtitle: 'Try adjusting your dates or resetting filters.',
            iconChild: Icon(Icons.hotel_outlined),
            primaryButtonLabel: 'Reset Filters',
            onPrimaryAction: () {
              actionTapped = true;
            },
          ),
        ),
      ),
    );

    // Verify elements are rendered
    expect(find.text('No Stays Found'), findsOneWidget);
    expect(find.text('Try adjusting your dates or resetting filters.'),
        findsOneWidget);
    expect(find.byIcon(Icons.hotel_outlined), findsOneWidget);
    expect(find.text('Reset Filters'), findsOneWidget);

    // Tap CTA button
    await tester.tap(find.text('Reset Filters'));
    await tester.pump();

    expect(actionTapped, isTrue);
  });
}
