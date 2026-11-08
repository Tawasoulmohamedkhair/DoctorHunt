import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/widgets/social_media_widget.dart';
import 'package:doctor_hunt/generated/assets.gen.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({
    VoidCallback? onGooglePressed,
    VoidCallback? onFacebookPressed,
  }) {
    return MaterialApp(
      home: TranslationProvider(
        child: Builder(
          builder: (context) => Scaffold(
            body: SocialMediaWidget(
              onGooglePressed: onGooglePressed,
              onFacebookPressed: onFacebookPressed,
            ),
          ),
        ),
      ),
    );
  }

  group('SocialMediaWidget', () {
    testWidgets('displays translated Google text', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(SocialMediaWidget));

      expect(find.text(Translations.of(context).google), findsOneWidget);
    });

    testWidgets('displays Google image', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image == Assets.images.google.provider(),
        ),
        findsOneWidget,
      );
    });

    testWidgets('calls onGooglePressed when Google item is tapped', (
      tester,
    ) async {
      var callbackCalled = false;

      await tester.pumpWidget(
        buildTestWidget(onGooglePressed: () => callbackCalled = true),
      );

      final context = tester.element(find.byType(SocialMediaWidget));

      await tester.tap(find.text(Translations.of(context).google));

      expect(callbackCalled, isTrue);
    });

    testWidgets('does not throw when onGooglePressed is null', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(SocialMediaWidget));

      await tester.tap(find.text(Translations.of(context).google));

      await tester.pump();

      expect(tester.takeException(), isNull);
    });

    testWidgets('uses the expected item height', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(SocialMediaWidget));

      final itemFinder = find.descendant(
        of: find.byType(SocialMediaWidget),
        matching: find.byType(InkWell),
      );

      final size = tester.getSize(itemFinder);

      expect(size.height, context.h(54));
    });

    testWidgets('uses white background and rounded corners', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(SocialMediaWidget),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container && widget.decoration is BoxDecoration,
          ),
        ),
      );

      final decoration = container.decoration! as BoxDecoration;

      expect(decoration.color, AppColors.white);
      expect(
        decoration.borderRadius,
        BorderRadius.circular(
          tester.element(find.byType(SocialMediaWidget)).r(12),
        ),
      );
    });

    testWidgets('uses the expected Google image dimensions', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(SocialMediaWidget));

      final image = tester.widget<Image>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image == Assets.images.google.provider(),
        ),
      );

      expect(image.width, context.w(20));
      expect(image.height, context.w(20));
    });

    testWidgets('does not display Facebook item', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Facebook'), findsNothing);
    });
  });
}
