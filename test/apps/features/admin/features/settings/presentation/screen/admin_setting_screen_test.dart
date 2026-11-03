
import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/di/injection.dart';
import 'package:doctor_hunt/apps/core/widgets/custom_elevated_button.dart';
import 'package:doctor_hunt/apps/core/widgets/logout_confirmation_dialog.dart';
import 'package:doctor_hunt/apps/features/admin/core/model/admin_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/settings/presentation/cubit/adminsetting_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/settings/presentation/cubit/adminsetting_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/settings/presentation/screen/admin_setting_screen.dart';
import 'package:doctor_hunt/apps/features/admin/features/settings/presentation/widget/admin_information.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAdminSettingsCubit extends MockCubit<AdminSettingsState>
    implements AdminSettingsCubit {}

class MockAdminModel extends Mock implements AdminModel {}

void main() {
  late MockAdminSettingsCubit cubit;
  late MockAdminModel admin;

  const initialState = AdminSettingsState();

  setUp(() {
    cubit = MockAdminSettingsCubit();
    admin = MockAdminModel();

    if (getIt.isRegistered<AdminSettingsCubit>()) {
      getIt.unregister<AdminSettingsCubit>();
    }

    getIt.registerFactory<AdminSettingsCubit>(() => cubit);

    when(() => cubit.loadAdminSettings()).thenAnswer((_) async {});

    when(() => admin.fullName).thenReturn('Ahmed Mohamed');
    when(() => admin.email).thenReturn('ahmed@example.com');
    when(() => admin.avatarUrl).thenReturn(null);
  });

  tearDown(() async {
    if (getIt.isRegistered<AdminSettingsCubit>()) {
      await getIt.unregister<AdminSettingsCubit>();
    }
  });

  Widget buildTestWidget() {
    return TranslationProvider(
      child: const MaterialApp(
        home: AdminSettingScreen(),
      ),
    );
  }

  Future<void> pumpTestScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(buildTestWidget());
  }

  Future<void> pumpWithState(
    WidgetTester tester,
    AdminSettingsState state, {
    AdminSettingsState? initial,
  }) async {
    whenListen(
      cubit,
      Stream.value(state),
      initialState: initial ?? initialState,
    );

    await pumpTestScreen(tester);
    await tester.pumpAndSettle();
  }

  Future<void> tapLogout(
    WidgetTester tester,
    Translations t,
  ) async {
    final logoutButton = find.text(t.logout);

    await tester.ensureVisible(logoutButton);
    await tester.tap(logoutButton);
    await tester.pumpAndSettle();
  }

  group('AdminSettingScreen', () {
    testWidgets('renders settings screen', (tester) async {
      whenListen(
        cubit,
        const Stream<AdminSettingsState>.empty(),
        initialState: initialState,
      );

      await pumpTestScreen(tester);

      final t = Translations.of(
        tester.element(find.byType(AdminSettingScreen)),
      );

      expect(find.text(t.settings), findsOneWidget);
      expect(find.byType(AdminInformationLoading), findsOneWidget);
      expect(find.byType(CustomElevatedButton), findsOneWidget);
    });

    testWidgets('calls loadAdminSettings when screen is opened', (
      tester,
    ) async {
      whenListen(
        cubit,
        const Stream<AdminSettingsState>.empty(),
        initialState: initialState,
      );

      await pumpTestScreen(tester);

      verify(() => cubit.loadAdminSettings()).called(1);
    });

    testWidgets('displays loading widget for initial state', (
      tester,
    ) async {
      whenListen(
        cubit,
        const Stream<AdminSettingsState>.empty(),
        initialState: initialState,
      );

      await pumpTestScreen(tester);

      expect(find.byType(AdminInformationLoading), findsOneWidget);
      expect(find.byType(AdminInformationError), findsNothing);
    });

    testWidgets('displays loading widget for loading state', (
      tester,
    ) async {
      await pumpWithState(
        tester,
        const AdminSettingsState(
          status: AdminSettingsStatus.loading,
        ),
      );

      expect(find.byType(AdminInformationLoading), findsOneWidget);
    });

    testWidgets('displays admin information when state is success', (
      tester,
    ) async {
      await pumpWithState(
        tester,
        AdminSettingsState(
          status: AdminSettingsStatus.success,
          admin: admin,
        ),
      );

      expect(find.byType(AdminInformation), findsOneWidget);
      expect(find.text('Ahmed Mohamed'), findsOneWidget);
      expect(find.text('ahmed@example.com'), findsOneWidget);
      expect(find.byType(AdminInformationLoading), findsNothing);
    });

    testWidgets('displays error widget when state is failure', (
      tester,
    ) async {
      await pumpWithState(
        tester,
        const AdminSettingsState(
          status: AdminSettingsStatus.failure,
          errorMessage: 'Unable to load admin information',
        ),
      );

      expect(find.byType(AdminInformationError), findsOneWidget);
      expect(
        find.text('Unable to load admin information'),
        findsOneWidget,
      );
      expect(find.byType(AdminInformationLoading), findsNothing);
    });

    testWidgets('opens logout confirmation dialog when logout is tapped', (
      tester,
    ) async {
      whenListen(
        cubit,
        const Stream<AdminSettingsState>.empty(),
        initialState: initialState,
      );

      await pumpTestScreen(tester);

      final t = Translations.of(
        tester.element(find.byType(AdminSettingScreen)),
      );

      await tapLogout(tester, t);

      expect(find.byType(LogoutConfirmationDialog), findsOneWidget);
    });

    testWidgets('does not close logout dialog before user confirmation', (
      tester,
    ) async {
      whenListen(
        cubit,
        const Stream<AdminSettingsState>.empty(),
        initialState: initialState,
      );

      await pumpTestScreen(tester);

      final t = Translations.of(
        tester.element(find.byType(AdminSettingScreen)),
      );

      await tapLogout(tester, t);

      expect(find.byType(LogoutConfirmationDialog), findsOneWidget);
    });

    testWidgets('closes logout dialog when Cancel is tapped', (
      tester,
    ) async {
      whenListen(
        cubit,
        const Stream<AdminSettingsState>.empty(),
        initialState: initialState,
      );

      await pumpTestScreen(tester);

      final t = Translations.of(
        tester.element(find.byType(AdminSettingScreen)),
      );

      await tapLogout(tester, t);

      final dialogContext = tester.element(
        find.byType(LogoutConfirmationDialog),
      );

      final cancelLabel = Translations.of(dialogContext).cancel;

      await tester.tap(find.text(cancelLabel));
      await tester.pumpAndSettle();

      expect(find.byType(LogoutConfirmationDialog), findsNothing);
    });
  });
}


