
import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/widgets/app_image.dart';
import 'package:doctor_hunt/apps/features/admin/core/model/admin_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/settings/presentation/cubit/adminsetting_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/settings/presentation/cubit/adminsetting_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/settings/presentation/widget/admin_information.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAdminSettingsCubit extends MockCubit<AdminSettingsState>
    implements AdminSettingsCubit {}

void main() {
  late MockAdminSettingsCubit cubit;

  final admin = AdminModel(
    fullName: 'Ahmed Mohamed',
    email: 'ahmed@example.com',
    avatarUrl: null,
    clinicLocation: 'Muscat',
  );

  setUp(() {
    cubit = MockAdminSettingsCubit();
    when(() => cubit.loadAdminSettings()).thenAnswer((_) async {});
  });

  Widget buildTestWidget(Widget child) {
    return TranslationProvider(
      child: BlocProvider<AdminSettingsCubit>.value(
        value: cubit,
        child: MaterialApp(
          home: Scaffold(
            body: child,
          ),
        ),
      ),
    );
  }

  group('AdminInformation', () {
    testWidgets('displays admin name and email', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(AdminInformation(settings: admin)),
      );

      expect(find.text('Ahmed Mohamed'), findsOneWidget);
      expect(find.text('ahmed@example.com'), findsOneWidget);
    });

    testWidgets('displays translated administrator when name is empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          AdminInformation(
            settings: AdminModel(
              fullName: '',
              email: 'ahmed@example.com',
              avatarUrl: null,
              clinicLocation: 'Muscat',
            ),
          ),
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(AdminInformation)),
      );

      expect(find.text(t.administrator), findsOneWidget);
    });

    testWidgets('displays translated administrator when name contains spaces', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          AdminInformation(
            settings: AdminModel(
              fullName: '   ',
              email: 'ahmed@example.com',
              avatarUrl: null,
              clinicLocation: 'Muscat',
            ),
          ),
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(AdminInformation)),
      );

      expect(find.text(t.administrator), findsOneWidget);
    });

    testWidgets('trims whitespace from admin name', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          AdminInformation(
            settings: AdminModel(
              fullName: '  Ahmed Mohamed  ',
              email: 'ahmed@example.com',
              avatarUrl: null,
              clinicLocation: 'Muscat',
            ),
          ),
        ),
      );

      expect(find.text('Ahmed Mohamed'), findsOneWidget);
      expect(find.text('  Ahmed Mohamed  '), findsNothing);
    });

    testWidgets('displays AppImage for admin avatar', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(AdminInformation(settings: admin)),
      );

      expect(find.byType(AppImage), findsOneWidget);
    });

    testWidgets('sets email text direction to left-to-right', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(AdminInformation(settings: admin)),
      );

      final emailText = tester.widget<Text>(
        find.text('ahmed@example.com'),
      );

      expect(emailText.textDirection, TextDirection.ltr);
    });

    testWidgets('uses text alignment based on current directionality', (
      tester,
    ) async {
      await tester.pumpWidget(
        TranslationProvider(
          child: BlocProvider<AdminSettingsCubit>.value(
            value: cubit,
            child: const MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: Scaffold(
                  body: AdminInformation(
                    settings: AdminModel(
                      fullName: 'Ahmed Mohamed',
                      email: 'ahmed@example.com',
                      avatarUrl: null,
                      clinicLocation: 'Muscat',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      final emailText = tester.widget<Text>(
        find.text('ahmed@example.com'),
      );

      expect(emailText.textDirection, TextDirection.ltr);
      expect(emailText.textAlign, TextAlign.right);
    });
  });

  group('AdminInformationLoading', () {
    testWidgets('displays loading placeholders', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const AdminInformationLoading()),
      );

      expect(find.byType(AdminInformationLoading), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      expect(find.byType(Container), findsWidgets);
    });
  });

  group('AdminInformationError', () {
    testWidgets('displays custom error message', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          const AdminInformationError(
            message: 'Failed to load admin information',
          ),
        ),
      );

      expect(
        find.text('Failed to load admin information'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('displays translated default error message', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(const AdminInformationError()),
      );

      final t = Translations.of(
        tester.element(find.byType(AdminInformationError)),
      );

      expect(find.text(t.unableToLoadAdminInformation), findsOneWidget);
    });

    testWidgets('displays retry button with translated tooltip', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(const AdminInformationError()),
      );

      final t = Translations.of(
        tester.element(find.byType(AdminInformationError)),
      );

      expect(find.byTooltip(t.retry), findsOneWidget);
    });

    testWidgets('calls loadAdminSettings when retry is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(const AdminInformationError()),
      );

      final t = Translations.of(
        tester.element(find.byType(AdminInformationError)),
      );

      await tester.tap(find.byTooltip(t.retry));

      verify(() => cubit.loadAdminSettings()).called(1);
    });
  });
}
