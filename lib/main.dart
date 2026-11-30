import 'dart:async';

import 'package:device_preview/device_preview.dart';
import 'package:doctor_hunt/apps/core/di/injection.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/cubit/auth_cubit.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/cubit/auth_cubit_state.dart';
import 'package:doctor_hunt/apps/features/patient/features/favourites/presentation/cubit/favorites_cubit.dart';
import 'package:doctor_hunt/apps/router/app_router.dart';
import 'package:doctor_hunt/apps/core/themes/app_theme.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
//import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['SUPABASE_PUBLISHABLE_KEY']!,
  );

  final prefs = await SharedPreferences.getInstance();
  final savedLocale = prefs.getString('app_locale');

  if (savedLocale == AppLocale.ar.languageTag) {
    await LocaleSettings.setLocale(AppLocale.ar);
  } else if (savedLocale == AppLocale.en.languageTag) {
    await LocaleSettings.setLocale(AppLocale.en);
  } else {
    LocaleSettings.useDeviceLocale();
  }

  await setupDependencies();

  final authCubit = getIt<AuthCubit>();
  final appRouter = createAppRouter(authCubit);

  unawaited(authCubit.restoreSession());

  runApp(
    DevicePreview(
      //enabled: !kReleaseMode,
      enabled: false,

      builder: (context) => TranslationProvider(
        child: MyApp(authCubit: authCubit, appRouter: appRouter),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({required this.authCubit, required this.appRouter, super.key});

  final GoRouter appRouter;
  final AuthCubit authCubit;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(value: authCubit),
        BlocProvider<FavoritesCubit>(create: (_) => getIt<FavoritesCubit>()),
      ],

      child: BlocListener<AuthCubit, AuthCubitState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.status == AuthStatus.unauthenticated,
        listener: (context, state) {
          context.read<FavoritesCubit>().clearFavorites();
        },
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: t.appName,
          routerConfig: appRouter,
          locale: TranslationProvider.of(context).flutterLocale,
          builder: DevicePreview.appBuilder,
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.lightTheme,
        ),
      ),
    );
  }
}
