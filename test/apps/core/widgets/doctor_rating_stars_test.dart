import 'package:doctor_hunt/apps/core/widgets/doctor_rating_stars.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget createWidget({
    required double rating,
    MainAxisAlignment mainAxisAlignment = MainAxisAlignment.start,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: DoctorRatingStars(
          rating: rating,
          mainAxisAlignment: mainAxisAlignment,
        ),
      ),
    );
  }

  group('DoctorRatingStars', () {
    testWidgets('displays five stars', (tester) async {
      await tester.pumpWidget(createWidget(rating: 4.5));

      expect(find.byType(Icon), findsNWidgets(5));
    });

    testWidgets('displays empty stars for zero rating', (tester) async {
      await tester.pumpWidget(createWidget(rating: 0));

      expect(find.byIcon(Icons.star_border), findsNWidgets(5));
      expect(find.byIcon(Icons.star), findsNothing);
      expect(find.byIcon(Icons.star_half), findsNothing);
    });

    testWidgets('displays three full stars for rating 3', (tester) async {
      await tester.pumpWidget(createWidget(rating: 3));

      expect(find.byIcon(Icons.star), findsNWidgets(3));
      expect(find.byIcon(Icons.star_border), findsNWidgets(2));
      expect(find.byIcon(Icons.star_half), findsNothing);
    });

    testWidgets('displays three full stars and one half star for rating 3.5', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(rating: 3.5));

      expect(find.byIcon(Icons.star), findsNWidgets(3));
      expect(find.byIcon(Icons.star_half), findsOneWidget);
      expect(find.byIcon(Icons.star_border), findsOneWidget);
    });

    testWidgets('displays five full stars for rating 5', (tester) async {
      await tester.pumpWidget(createWidget(rating: 5));

      expect(find.byIcon(Icons.star), findsNWidgets(5));
      expect(find.byIcon(Icons.star_half), findsNothing);
      expect(find.byIcon(Icons.star_border), findsNothing);
    });

    testWidgets('clamps negative rating to zero', (tester) async {
      await tester.pumpWidget(createWidget(rating: -2));

      expect(find.byIcon(Icons.star_border), findsNWidgets(5));
      expect(find.byIcon(Icons.star), findsNothing);
      expect(find.byIcon(Icons.star_half), findsNothing);
    });

    testWidgets('clamps rating above five to five', (tester) async {
      await tester.pumpWidget(createWidget(rating: 7));

      expect(find.byIcon(Icons.star), findsNWidgets(5));
      expect(find.byIcon(Icons.star_half), findsNothing);
      expect(find.byIcon(Icons.star_border), findsNothing);
    });

    testWidgets('uses the provided mainAxisAlignment', (tester) async {
      await tester.pumpWidget(
        createWidget(rating: 4, mainAxisAlignment: MainAxisAlignment.center),
      );

      final row = tester.widget<Row>(find.byType(Row));

      expect(row.mainAxisAlignment, MainAxisAlignment.center);
    });
  });
}
