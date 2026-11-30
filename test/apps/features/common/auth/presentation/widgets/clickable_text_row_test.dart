import 'package:doctor_hunt/apps/features/common/auth/presentation/widgets/clickable_text_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ClickableTextRow', () {
    late bool wasTapped;

    setUp(() {
      wasTapped = false;
    });

    Widget createWidget() {
      return MaterialApp(
        home: Scaffold(
          body: ClickableTextRow(
            text1: 'Already have an account?',
            text2: 'Login',
            onTap: () {
              wasTapped = true;
            },
          ),
        ),
      );
    }

    testWidgets('displays both text values', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('Already have an account?'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
    });

    testWidgets('displays texts inside a Row', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(Row), findsOneWidget);
    });

    testWidgets('calls onTap when the second text is tapped', (tester) async {
      await tester.pumpWidget(createWidget());

      await tester.tap(find.text('Login'));
      await tester.pump();

      expect(wasTapped, isTrue);
    });

    testWidgets('does not call onTap when the first text is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      await tester.tap(find.text('Already have an account?'));
      await tester.pump();

      expect(wasTapped, isFalse);
    });
  });
}
