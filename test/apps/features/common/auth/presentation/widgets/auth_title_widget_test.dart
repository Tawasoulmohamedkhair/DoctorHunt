
import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/widgets/auth_title_widget.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({
    String title = 'Welcome Back',
    String description = 'Sign in to continue',
  }) {
    return MaterialApp(
      home: Scaffold(
        body: AuthTitleWidget(
          title: title,
          description: description,
        ),
      ),
    );
  }

  group('AuthTitleWidget', () {
    testWidgets('displays the title and description', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Sign in to continue'), findsOneWidget);
    });

    testWidgets('displays custom title and description', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          title: 'Create Account',
          description: 'Enter your details to get started',
        ),
      );

      expect(find.text('Create Account'), findsOneWidget);
      expect(
        find.text('Enter your details to get started'),
        findsOneWidget,
      );
    });

    testWidgets('uses the expected title text style', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.text('Welcome Back'));
      final title = tester.widget<Text>(
        find.text('Welcome Back'),
      );

      expect(title.style, context.medium24black);
    });

    testWidgets('uses the expected description text style', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(
        find.text('Sign in to continue'),
      );

      final description = tester.widget<Text>(
        find.text('Sign in to continue'),
      );

      expect(description.style, context.regular14textSub);
    });

    testWidgets('centers the description text', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final description = tester.widget<Text>(
        find.text('Sign in to continue'),
      );

      expect(description.textAlign, TextAlign.center);
    });

    testWidgets('uses minimum main axis size for the column', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final column = tester.widget<Column>(
        find.descendant(
          of: find.byType(AuthTitleWidget),
          matching: find.byType(Column),
        ),
      );

      expect(column.mainAxisSize, MainAxisSize.min);
    });

    testWidgets('uses responsive height for spacing between texts', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(
        find.byType(AuthTitleWidget),
      );

      final spacing = tester.widget<SizedBox>(
        find.descendant(
          of: find.byType(AuthTitleWidget),
          matching: find.byType(SizedBox),
        ),
      );

      expect(spacing.height, context.h(15));
    });
  });
}
