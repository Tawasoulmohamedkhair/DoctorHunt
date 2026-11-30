import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctors_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const testTitle = 'No doctors found';
  const testMessage = 'There are no doctors available at the moment.';

  Widget buildTestWidget({
    String title = testTitle,
    String message = testMessage,
    IconData icon = Icons.medical_services_outlined,
    String? actionLabel,
    VoidCallback? onAction,
    ThemeData? theme,
  }) {
    return MaterialApp(
      theme: theme,
      home: Scaffold(
        body: DoctorsEmptyState(
          title: title,
          message: message,
          icon: icon,
          actionLabel: actionLabel,
          onAction: onAction,
        ),
      ),
    );
  }

  group('DoctorsEmptyState', () {
    testWidgets('displays the provided title', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text(testTitle), findsOneWidget);
    });

    testWidgets('displays the provided message', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text(testMessage), findsOneWidget);
    });

    testWidgets('displays the default medical services icon', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byIcon(Icons.medical_services_outlined), findsOneWidget);
    });

    testWidgets('displays a custom icon when provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(icon: Icons.search_off));

      expect(find.byIcon(Icons.search_off), findsOneWidget);
      expect(find.byIcon(Icons.medical_services_outlined), findsNothing);
    });

    testWidgets('displays action button when label and callback are provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(actionLabel: 'Retry', onAction: () {}),
      );

      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('calls onAction when action button is tapped', (tester) async {
      var actionCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          actionLabel: 'Retry',
          onAction: () => actionCalled = true,
        ),
      );

      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(actionCalled, isTrue);
    });

    testWidgets('does not display action button when callback is null', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(actionLabel: 'Retry'));

      expect(find.byType(FilledButton), findsNothing);
      expect(find.text('Retry'), findsNothing);
    });

    testWidgets('does not display action button when label is null', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(onAction: () {}));

      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('does not display action button when both are null', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('uses centered text alignment for title and message', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final title = tester.widget<Text>(find.text(testTitle));

      final message = tester.widget<Text>(find.text(testMessage));

      expect(title.textAlign, TextAlign.center);
      expect(message.textAlign, TextAlign.center);
    });

    testWidgets('uses theme primary container color for icon background', (
      tester,
    ) async {
      final theme = ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
      );

      await tester.pumpWidget(buildTestWidget(theme: theme));

      final iconContainerFinder = find.descendant(
        of: find.byType(DoctorsEmptyState),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).shape == BoxShape.circle,
        ),
      );

      final container = tester.widget<Container>(iconContainerFinder);

      final decoration = container.decoration! as BoxDecoration;

      expect(decoration.color, theme.colorScheme.primaryContainer);
    });

    testWidgets('uses theme primary color for the icon', (tester) async {
      final theme = ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
      );

      await tester.pumpWidget(buildTestWidget(theme: theme));

      final icon = tester.widget<Icon>(
        find.byIcon(Icons.medical_services_outlined),
      );

      expect(icon.color, theme.colorScheme.primary);
    });

    testWidgets('uses responsive icon size', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(DoctorsEmptyState));

      final iconContainerFinder = find.descendant(
        of: find.byType(DoctorsEmptyState),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).shape == BoxShape.circle,
        ),
      );

      final iconContainerSize = tester.getSize(iconContainerFinder);

      expect(iconContainerSize.width, context.w(80));
      expect(iconContainerSize.height, context.w(80));
    });

    testWidgets('uses responsive icon size for the icon itself', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(DoctorsEmptyState));

      final icon = tester.widget<Icon>(
        find.byIcon(Icons.medical_services_outlined),
      );

      expect(icon.size, context.r(40));
    });

    testWidgets('wraps content with Semantics container', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final semanticsFinder = find.descendant(
        of: find.byType(DoctorsEmptyState),
        matching: find.byType(Semantics),
      );

      final semanticsWidgets = tester.widgetList<Semantics>(semanticsFinder);

      final containerSemantics = semanticsWidgets.where(
        (semantics) => semantics.container,
      );

      expect(containerSemantics, hasLength(1));
    });

    testWidgets('excludes decorative icon from semantics', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final iconFinder = find.byIcon(Icons.medical_services_outlined);

      expect(iconFinder, findsOneWidget);

      final excludeSemanticsFinder = find.ancestor(
        of: iconFinder,
        matching: find.byType(ExcludeSemantics),
      );

      expect(excludeSemanticsFinder, findsOneWidget);

      final excludeSemantics = tester.widget<ExcludeSemantics>(
        excludeSemanticsFinder,
      );

      expect(excludeSemantics.excluding, isTrue);
    });
  });
}
