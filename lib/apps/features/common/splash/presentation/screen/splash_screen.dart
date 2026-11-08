import 'package:doctor_hunt/apps/core/di/injection.dart';
import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/cubit/auth_cubit.dart';
import 'package:doctor_hunt/apps/router/app_routers.dart';
import 'package:doctor_hunt/generated/assets.gen.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const String _onboardingKey = 'hasSeenOnboarding';

  bool _navigationStarted = false;

  @override
  void initState() {
    super.initState();
    _checkUserStatus();
  }

  Future<void> _checkUserStatus() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final authCubit = context.read<AuthCubit>();

    if (!authCubit.state.isSessionChecked) {
      await authCubit.stream.firstWhere((state) => state.isSessionChecked);
    }

    if (!mounted || _navigationStarted) return;

    final authState = authCubit.state;

    // Authenticated users are redirected by GoRouter.
    if (authState.user != null) return;

    _navigationStarted = true;

    final prefs = getIt<SharedPreferences>();
    final hasSeenOnboarding = prefs.getBool(_onboardingKey) ?? false;

    if (!mounted) return;

    if (hasSeenOnboarding) {
      const ChooseRoleRoute().go(context);
    } else {
      const OnboardingRoute().go(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(Assets.images.bg.path),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                Assets.images.logo.path,
                width: context.w(70),
                height: context.w(70),
              ),
              SizedBox(height: context.h(11)),
              Text(t.appName, style: context.semiBold25textMain),
            ],
          ),
        ),
      ),
    );
  }
}
