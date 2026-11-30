
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/widgets/appointment_message_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MessageView', () {
    Widget buildTestWidget({
      required String message,
      String? actionLabel,
      VoidCallback? onAction,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: MessageView(
            message: message,
            actionLabel: actionLabel,
            onAction: onAction,
          ),
        ),
      );
    }

    testWidgets('displays the message', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(message: 'No appointments found'),
      );

      expect(find.text('No appointments found'), findsOneWidget);
    });

    testWidgets('displays the event note icon with correct styling',
        (tester) async {
      await tester.pumpWidget(
        buildTestWidget(message: 'No appointments found'),
      );

      final iconFinder = find.byIcon(Icons.event_note_outlined);

      expect(iconFinder, findsOneWidget);

      final icon = tester.widget<Icon>(iconFinder);

      expect(icon.size, 48);
      expect(icon.color, AppColors.primary);
    });

    testWidgets('does not display action button when actionLabel is null',
        (tester) async {
      await tester.pumpWidget(
        buildTestWidget(message: 'No appointments found'),
      );

      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('does not display action button when onAction is null',
        (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          message: 'No appointments found',
          actionLabel: 'Try again',
        ),
      );

      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('displays action button when both action properties exist',
        (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          message: 'No appointments found',
          actionLabel: 'Try again',
          onAction: () {},
        ),
      );

      expect(find.text('Try again'), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('calls onAction when action button is tapped',
        (tester) async {
      var wasPressed = false;

      await tester.pumpWidget(
        buildTestWidget(
          message: 'No appointments found',
          actionLabel: 'Try again',
          onAction: () {
            wasPressed = true;
          },
        ),
      );

      await tester.tap(find.text('Try again'));
      await tester.pump();

      expect(wasPressed, isTrue);
    });
  });
}
