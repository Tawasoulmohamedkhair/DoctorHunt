
import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/widgets/auth_background.dart';
import 'package:doctor_hunt/generated/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({
    EdgeInsetsGeometry? padding,
    Widget? child,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: AuthBackground(
          padding: padding,
          child: child ?? const Text('Auth Content'),
        ),
      ),
    );
  }

  group('AuthBackground', () {
    testWidgets('displays the provided child', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: const Text('Login Screen'),
        ),
      );

      expect(find.text('Login Screen'), findsOneWidget);
    });

    testWidgets('uses the provided child widget', (tester) async {
      const child = Icon(Icons.login);

      await tester.pumpWidget(
        buildTestWidget(child: child),
      );

      expect(find.byIcon(Icons.login), findsOneWidget);

      final background = tester.widget<AuthBackground>(
        find.byType(AuthBackground),
      );

      expect(background.child, child);
    });

    testWidgets('uses full available width and height', (tester) async {
     tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestWidget());

      final backgroundSize = tester.getSize(
        find.byType(AuthBackground),
      );

      expect(backgroundSize.width, 400);
      expect(backgroundSize.height, 800);
    });

    testWidgets('uses default horizontal padding when padding is null', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(
        find.byType(AuthBackground),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(AuthBackground),
          matching: find.byType(Container),
        ),
      );

      final expectedPadding = EdgeInsets.symmetric(
        horizontal: context.w(20),
      );

      expect(container.padding, expectedPadding);
    });

    testWidgets('uses custom padding when provided', (tester) async {
      const customPadding = EdgeInsets.fromLTRB(
        16,
        24,
        16,
        32,
      );

      await tester.pumpWidget(
        buildTestWidget(padding: customPadding),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(AuthBackground),
          matching: find.byType(Container),
        ),
      );

      expect(container.padding, customPadding);
    });

    testWidgets('uses the correct background image asset', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(AuthBackground),
          matching: find.byType(Container),
        ),
      );

      final decoration = container.decoration! as BoxDecoration;
      final image = decoration.image!;

      expect(
        image.image,
        isA<AssetImage>(),
      );

      final assetImage = image.image as AssetImage;

      expect(
        assetImage.assetName,
        Assets.images.bg.path,
      );
    });

    testWidgets('uses BoxFit.cover for the background image', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(AuthBackground),
          matching: find.byType(Container),
        ),
      );

      final decoration = container.decoration! as BoxDecoration;

      expect(
        decoration.image!.fit,
        BoxFit.cover,
      );
    });

    testWidgets('uses custom padding without changing the child', (
      tester,
    ) async {
      const customPadding = EdgeInsets.all(24);

      await tester.pumpWidget(
        buildTestWidget(
          padding: customPadding,
          child: const Text('Welcome'),
        ),
      );

      expect(find.text('Welcome'), findsOneWidget);

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(AuthBackground),
          matching: find.byType(Container),
        ),
      );

      expect(container.padding, customPadding);
    });
  });
}
