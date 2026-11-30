import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/cubit/monthly_schedule_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/cubit/monthly_schedule_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/screen/monthly_schedule_screen.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/monthly_calendar_grid.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/monthly_schedule_error_view.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockMonthlyScheduleCubit extends MockCubit<MonthlyScheduleState>
    implements MonthlyScheduleCubit {}

void main() {
  late MockMonthlyScheduleCubit cubit;

  Widget createWidget(MonthlyScheduleState state) {
    whenListen(
      cubit,
      const Stream<MonthlyScheduleState>.empty(),
      initialState: state,
    );

    return TranslationProvider(
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: BlocProvider<MonthlyScheduleCubit>.value(
          value: cubit,
          child: const MonthlyScheduleScreen(),
        ),
      ),
    );
  }

  setUp(() {
    cubit = MockMonthlyScheduleCubit();

    when(() => cubit.previousMonth()).thenAnswer((_) async {});
    when(() => cubit.nextMonth()).thenAnswer((_) async {});
    when(() => cubit.retry()).thenAnswer((_) async {});
  });

  group('MonthlyScheduleScreen', () {
    testWidgets('displays the app bar title', (tester) async {
      await tester.pumpWidget(createWidget(const MonthlyScheduleState()));

      expect(find.text(t.monthlySchedule), findsOneWidget);
    });

    testWidgets('displays loading indicator for initial state', (tester) async {
      await tester.pumpWidget(createWidget(const MonthlyScheduleState()));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays loading indicator for loading state', (tester) async {
      await tester.pumpWidget(
        createWidget(
          const MonthlyScheduleState(status: MonthlyScheduleStatus.loading),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays calendar for success state', (tester) async {
      await tester.pumpWidget(
        createWidget(
          MonthlyScheduleState(
            status: MonthlyScheduleStatus.success,
            selectedMonth: DateTime(2026, 11),
          ),
        ),
      );

      expect(find.byType(MonthlyCalendarGrid), findsOneWidget);
    });

    testWidgets('displays error view for failure state', (tester) async {
      await tester.pumpWidget(
        createWidget(
          MonthlyScheduleState(
            status: MonthlyScheduleStatus.failure,
            selectedMonth: DateTime(2026, 11),
          ),
        ),
      );

      expect(find.byType(MonthlyScheduleErrorView), findsOneWidget);
    });

    testWidgets('calls previousMonth when previous button is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(
        createWidget(
          MonthlyScheduleState(
            status: MonthlyScheduleStatus.success,
            selectedMonth: DateTime(2026, 11),
          ),
        ),
      );

      final buttons = find.byType(IconButton);

      await tester.tap(buttons.first);
      await tester.pump();

      verify(() => cubit.previousMonth()).called(1);
    });

    testWidgets('calls nextMonth when next button is tapped', (tester) async {
      await tester.pumpWidget(
        createWidget(
          MonthlyScheduleState(
            status: MonthlyScheduleStatus.success,
            selectedMonth: DateTime(2026, 11),
          ),
        ),
      );

      final buttons = find.byType(IconButton);

      await tester.tap(buttons.last);
      await tester.pump();

      verify(() => cubit.nextMonth()).called(1);
    });

    testWidgets('calls retry when retry button is tapped', (tester) async {
      await tester.pumpWidget(
        createWidget(
          MonthlyScheduleState(
            status: MonthlyScheduleStatus.failure,
            selectedMonth: DateTime(2026, 11),
          ),
        ),
      );

      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      verify(() => cubit.retry()).called(1);
    });
  });
}
