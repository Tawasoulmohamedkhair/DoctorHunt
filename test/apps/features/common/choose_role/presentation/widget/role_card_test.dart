import 'package:doctor_hunt/apps/features/common/choose_role/presentation/widget/role_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget createWidget({required bool isSelected, VoidCallback? onTap}) {
    return MaterialApp(
      home: Scaffold(
        body: RoleCard(
          title: 'Patient',
          description: 'Find doctors and book appointments',
          icon: Icons.person_outline_rounded,
          isSelected: isSelected,
          onTap: onTap ?? () {},
        ),
      ),
    );
  }

  group('RoleCard', () {
    testWidgets('should display the title and description', (tester) async {
      await tester.pumpWidget(createWidget(isSelected: false));

      expect(find.text('Patient'), findsOneWidget);
      expect(find.text('Find doctors and book appointments'), findsOneWidget);
    });

    testWidgets('should display the check icon when selected', (tester) async {
      await tester.pumpWidget(createWidget(isSelected: true));

      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('should not display the check icon when not selected', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(isSelected: false));

      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('should call onTap when the card is tapped', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        createWidget(isSelected: false, onTap: () => tapped = true),
      );

      await tester.tap(find.byType(RoleCard));

      expect(tapped, isTrue);
    });
  });
}
