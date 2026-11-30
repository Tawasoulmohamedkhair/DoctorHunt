
import 'dart:async';

import 'package:doctor_hunt/apps/features/admin/core/model/admin_model.dart';
import 'package:doctor_hunt/apps/features/admin/core/repository/admin_repository.dart';
import 'package:doctor_hunt/apps/features/admin/features/profile/presentation/cubit/adminprofile_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/profile/presentation/screen/admin_profile_screen.dart';
import 'package:doctor_hunt/apps/features/admin/features/profile/presentation/widgets/admin_profile_fields.dart';
import 'package:doctor_hunt/apps/features/admin/features/profile/presentation/widgets/admin_profile_image.dart';
import 'package:doctor_hunt/apps/features/admin/features/profile/presentation/widgets/admin_profile_save_button.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding_platform_interface/geocoding_platform_interface.dart'
    as geo;
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockAdminRepository extends Mock implements AdminRepository {}

class FakeGeocodingPlatformFactory extends geo.GeocodingPlatformFactory {
  final FakeGeocoding geocoding;

  FakeGeocodingPlatformFactory(this.geocoding);

  @override
  geo.Geocoding createGeocoding(geo.GeocodingCreationParams params) {
    return geocoding;
  }
}

class FakeGeocoding extends geo.Geocoding {
  FakeGeocoding()
      : super.implementation(
          const geo.GeocodingCreationParams(),
        );

  List<geo.Placemark> placemarks = [];

  Object? error;

  Completer<List<geo.Placemark>>? completer;

  @override
  Future<List<geo.Placemark>> placemarkFromCoordinates(
    double latitude,
    double longitude, {
    Locale? locale,
  }) async {
    if (completer != null) {
      return completer!.future;
    }

    if (error != null) {
      throw error!;
    }

    return placemarks;
  }
}

void main() {
  late MockAdminRepository repository;
  late AdminProfileCubit cubit;
  late FakeGeocoding fakeGeocoding;

  const admin = AdminModel(
    fullName: 'Ahmed Mohammed',
    email: 'admin@example.com',
    avatarUrl: null,
    clinicLocation: 'Muscat, Oman',
    latitude: 23.5880,
    longitude: 58.3829,
  );

  setUp(() {
    repository = MockAdminRepository();

    fakeGeocoding = FakeGeocoding();

    geo.GeocodingPlatformFactory.instance =
        FakeGeocodingPlatformFactory(fakeGeocoding);

    when(() => repository.getAdmin()).thenAnswer(
      (_) async => admin,
    );
  });

  Future<AdminProfileCubit> createLoadedCubit() async {
    final newCubit = AdminProfileCubit(repository);
    await newCubit.loadProfile();
    return newCubit;
  }

  Widget buildTestWidget(AdminProfileCubit profileCubit) {
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) {
            return Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => context.push('/profile'),
                  child: const Text('Open profile'),
                ),
              ),
            );
          },
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) {
            return BlocProvider.value(
              value: profileCubit,
              child: const AdminProfileScreen(),
            );
          },
        ),
      ],
    );

    return TranslationProvider(
      child: MaterialApp.router(
        routerConfig: router,
      ),
    );
  }

  Future<void> openProfile(
    WidgetTester tester,
    AdminProfileCubit profileCubit,
  ) async {
    await tester.pumpWidget(buildTestWidget(profileCubit));

    await tester.tap(find.text('Open profile'));
    await tester.pumpAndSettle();
  }

  group('AdminProfileScreen', () {
    setUp(() async {
      cubit = await createLoadedCubit();
    });

    tearDown(() async {
      await cubit.close();
    });

    testWidgets('displays the profile screen', (tester) async {
      await openProfile(tester, cubit);

      expect(find.byType(AdminProfileScreen), findsOneWidget);
    });

    testWidgets('displays translated app bar title', (tester) async {
      await openProfile(tester, cubit);

      final t = Translations.of(
        tester.element(find.byType(AdminProfileScreen)),
      );

      expect(find.text(t.adminprofile), findsOneWidget);
    });

    testWidgets('displays admin profile information', (tester) async {
      await openProfile(tester, cubit);

      expect(find.text(admin.fullName), findsOneWidget);
      expect(find.text(admin.email), findsOneWidget);
      expect(find.text(admin.clinicLocation), findsOneWidget);
    });

    testWidgets('displays profile image widget', (tester) async {
      await openProfile(tester, cubit);

      expect(find.byType(AdminProfileImage), findsOneWidget);
    });

    testWidgets('displays profile fields widget', (tester) async {
      await openProfile(tester, cubit);

      expect(find.byType(AdminProfileFields), findsOneWidget);
    });

    testWidgets('displays save button', (tester) async {
      await openProfile(tester, cubit);

      final t = Translations.of(
        tester.element(find.byType(AdminProfileScreen)),
      );

      expect(find.byType(AdminProfileSaveButton), findsOneWidget);
      expect(find.text(t.savechange), findsOneWidget);
    });

    testWidgets('shows loading indicator while profile is loading',
        (tester) async {
      final completer = Completer<AdminModel>();

      when(() => repository.getAdmin()).thenAnswer(
        (_) => completer.future,
      );

      final loadingCubit = AdminProfileCubit(repository);

      await tester.pumpWidget(
        TranslationProvider(
          child: BlocProvider.value(
            value: loadingCubit,
            child: const MaterialApp(
              home: AdminProfileScreen(),
            ),
          ),
        ),
      );

      final loadingFuture = loadingCubit.loadProfile();

      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(admin);
      await loadingFuture;

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(admin.fullName), findsOneWidget);

      await loadingCubit.close();
    });

    testWidgets('shows error message when profile loading fails',
        (tester) async {
      when(() => repository.getAdmin()).thenThrow(
        Exception('Load failed'),
      );

      await cubit.close();
      cubit = AdminProfileCubit(repository);

      await openProfile(tester, cubit);

      await cubit.loadProfile();

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final t = Translations.of(
        tester.element(find.byType(AdminProfileScreen)),
      );

      expect(find.text(t.unableToLoadAdminProfile), findsOneWidget);
    });

    testWidgets('shows validation message when full name is empty',
        (tester) async {
      await openProfile(tester, cubit);

      final t = Translations.of(
        tester.element(find.byType(AdminProfileScreen)),
      );

      final nameField = find.byType(EditableText).first;

      await tester.enterText(nameField, '');

      await tester.tap(find.byType(AdminProfileSaveButton));
      await tester.pump();

      expect(find.text(t.enterYourFullName), findsOneWidget);

      verifyNever(
        () => repository.updateProfile(
          fullName: any(named: 'fullName'),
          clinicLocation: any(named: 'clinicLocation'),
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      );
    });

    testWidgets('shows validation message when location is empty',
        (tester) async {
      await openProfile(tester, cubit);

      final t = Translations.of(
        tester.element(find.byType(AdminProfileScreen)),
      );

      final locationField = find.byType(EditableText).last;

      await tester.enterText(locationField, '');

      await tester.tap(find.byType(AdminProfileSaveButton));
      await tester.pump();

      expect(find.text(t.selectClinicLocation), findsOneWidget);

      verifyNever(
        () => repository.updateProfile(
          fullName: any(named: 'fullName'),
          clinicLocation: any(named: 'clinicLocation'),
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      );
    });

    testWidgets('shows validation message when coordinates are missing',
        (tester) async {
      await cubit.close();

      when(() => repository.getAdmin()).thenAnswer(
        (_) async => const AdminModel(
          fullName: 'Ahmed Mohammed',
          email: 'admin@example.com',
          clinicLocation: 'Muscat, Oman',
        ),
      );

      cubit = await createLoadedCubit();

      await openProfile(tester, cubit);

      final t = Translations.of(
        tester.element(find.byType(AdminProfileScreen)),
      );

      await tester.tap(find.byType(AdminProfileSaveButton));
      await tester.pump();

      expect(find.text(t.selectLocationCoordinates), findsOneWidget);

      verifyNever(
        () => repository.updateProfile(
          fullName: any(named: 'fullName'),
          clinicLocation: any(named: 'clinicLocation'),
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      );
    });

    testWidgets('calls updateProfile when valid data is submitted',
        (tester) async {
      when(
        () => repository.updateProfile(
          fullName: any(named: 'fullName'),
          clinicLocation: any(named: 'clinicLocation'),
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      ).thenAnswer((_) async {});

      await openProfile(tester, cubit);

      final nameField = find.byType(EditableText).first;

      await tester.enterText(nameField, 'New Admin Name');

      await tester.tap(find.byType(AdminProfileSaveButton));

      // Process the save operation and the resulting GoRouter pop.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      verify(
        () => repository.updateProfile(
          fullName: 'New Admin Name',
          clinicLocation: admin.clinicLocation,
          latitude: admin.latitude,
          longitude: admin.longitude,
        ),
      ).called(1);

      expect(find.text('Open profile'), findsOneWidget);
    });

    testWidgets('shows failure message when profile update fails',
        (tester) async {
      when(
        () => repository.updateProfile(
          fullName: any(named: 'fullName'),
          clinicLocation: any(named: 'clinicLocation'),
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      ).thenThrow(Exception('Update failed'));

      await openProfile(tester, cubit);

      final t = Translations.of(
        tester.element(find.byType(AdminProfileScreen)),
      );

      await tester.tap(find.byType(AdminProfileSaveButton));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(t.unableToSaveAdminProfile), findsOneWidget);
    });
  });
}
