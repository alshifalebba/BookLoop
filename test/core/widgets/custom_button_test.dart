import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bookloop/core/widgets/custom_button.dart';
import 'package:bookloop/core/constants/app_colors.dart';

void main() {
  group('CustomButton Widget Tests', () {
    testWidgets('renders button text correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomButton(
              text: 'Click Me',
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.text('Click Me'), findsOneWidget);
    });

    testWidgets('shows loading indicator when isLoading is true', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomButton(
              text: 'Click Me',
              onPressed: () {},
              isLoading: true,
            ),
          ),
        ),
      );

      // Verify text is NOT visible (or at least replaced by loader logic)
      expect(find.text('Click Me'), findsNothing);
      // Verify CircularProgressIndicator is present
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomButton(
              text: 'Tap',
              onPressed: () => pressed = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CustomButton));
      expect(pressed, true);
    });
  });
}
