import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_draft_actions.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({
    bool isSaving = false,
    bool isPublishing = false,
    bool isBusy = false,
    bool canPublish = true,
    bool hasUnsavedChanges = false,
    VoidCallback? onSave,
    VoidCallback? onPublish,
  }) {
    return MaterialApp(
      home: TranslationProvider(
        child: Builder(
          builder: (context) => Scaffold(
            body: ScheduleDraftActions(
              isSaving: isSaving,
              isPublishing: isPublishing,
              isBusy: isBusy,
              canPublish: canPublish,
              hasUnsavedChanges: hasUnsavedChanges,
              onSave: onSave ?? () {},
              onPublish: onPublish ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  group('ScheduleDraftActions', () {
    testWidgets('displays save and publish buttons', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(ScheduleDraftActions)),
      );

      expect(find.text(t.saveDraft), findsOneWidget);
      expect(find.text(t.publish), findsOneWidget);
    });

    testWidgets('disables save button when there are no unsaved changes', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(hasUnsavedChanges: false));

      final t = Translations.of(
        tester.element(find.byType(ScheduleDraftActions)),
      );

      final saveButton = tester.widget<OutlinedButton>(
        find.ancestor(
          of: find.text(t.saveDraft),
          matching: find.byType(OutlinedButton),
        ),
      );

      expect(saveButton.onPressed, isNull);
    });

    testWidgets('calls onSave when save button is tapped', (tester) async {
      var saveCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          hasUnsavedChanges: true,
          onSave: () => saveCalled = true,
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(ScheduleDraftActions)),
      );

      await tester.tap(find.text(t.saveDraft));

      expect(saveCalled, isTrue);
    });

    testWidgets('calls onPublish when publish button is tapped', (
      tester,
    ) async {
      var publishCalled = false;

      await tester.pumpWidget(
        buildTestWidget(onPublish: () => publishCalled = true),
      );

      final t = Translations.of(
        tester.element(find.byType(ScheduleDraftActions)),
      );

      await tester.tap(find.text(t.publish));

      expect(publishCalled, isTrue);
    });

    testWidgets('disables save button when busy', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isBusy: true, hasUnsavedChanges: true),
      );

      final t = Translations.of(
        tester.element(find.byType(ScheduleDraftActions)),
      );

      final saveButton = tester.widget<OutlinedButton>(
        find.ancestor(
          of: find.text(t.saveDraft),
          matching: find.byType(OutlinedButton),
        ),
      );

      expect(saveButton.onPressed, isNull);
    });

    testWidgets('does not call onSave when busy', (tester) async {
      var saveCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          isBusy: true,
          hasUnsavedChanges: true,
          onSave: () => saveCalled = true,
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(ScheduleDraftActions)),
      );

      await tester.tap(find.text(t.saveDraft), warnIfMissed: false);

      expect(saveCalled, isFalse);
    });

    testWidgets('disables publish button when cannot publish', (tester) async {
      await tester.pumpWidget(buildTestWidget(canPublish: false));

      final t = Translations.of(
        tester.element(find.byType(ScheduleDraftActions)),
      );

      final publishButton = tester.widget<ElevatedButton>(
        find.ancestor(
          of: find.text(t.publish),
          matching: find.byType(ElevatedButton),
        ),
      );

      expect(publishButton.onPressed, isNull);
    });

    testWidgets('disables publish button when busy', (tester) async {
      await tester.pumpWidget(buildTestWidget(isBusy: true, canPublish: true));

      final t = Translations.of(
        tester.element(find.byType(ScheduleDraftActions)),
      );

      final publishButton = tester.widget<ElevatedButton>(
        find.ancestor(
          of: find.text(t.publish),
          matching: find.byType(ElevatedButton),
        ),
      );

      expect(publishButton.onPressed, isNull);
    });

    testWidgets('does not call onPublish when cannot publish', (tester) async {
      var publishCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          canPublish: false,
          onPublish: () => publishCalled = true,
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(ScheduleDraftActions)),
      );

      await tester.tap(find.text(t.publish), warnIfMissed: false);

      expect(publishCalled, isFalse);
    });

    testWidgets('does not call onPublish when busy', (tester) async {
      var publishCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          isBusy: true,
          canPublish: true,
          onPublish: () => publishCalled = true,
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(ScheduleDraftActions)),
      );

      await tester.tap(find.text(t.publish), warnIfMissed: false);

      expect(publishCalled, isFalse);
    });

    testWidgets('shows save loading indicator when saving', (tester) async {
      await tester.pumpWidget(buildTestWidget(isSaving: true));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      final t = Translations.of(
        tester.element(find.byType(ScheduleDraftActions)),
      );

      expect(find.text(t.saveDraft), findsNothing);
    });

    testWidgets('shows publish loading indicator when publishing', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(isPublishing: true));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      final t = Translations.of(
        tester.element(find.byType(ScheduleDraftActions)),
      );

      expect(find.text(t.publish), findsNothing);
    });

    testWidgets('shows unsaved changes message when changes exist', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(hasUnsavedChanges: true));

      final t = Translations.of(
        tester.element(find.byType(ScheduleDraftActions)),
      );

      expect(find.text(t.saveChangesBeforePublishing), findsOneWidget);
    });

    testWidgets('hides unsaved changes message when no changes exist', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(hasUnsavedChanges: false));

      final t = Translations.of(
        tester.element(find.byType(ScheduleDraftActions)),
      );

      expect(find.text(t.saveChangesBeforePublishing), findsNothing);
    });

    testWidgets('renders without layout exceptions', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(tester.takeException(), isNull);
    });
  });
}
