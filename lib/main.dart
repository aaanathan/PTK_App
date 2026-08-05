import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/core/pdf_engine/syncfusion_pdf_engine.dart';
import 'package:ptk_app/data/repositories/pdf_file_repository.dart';
import 'package:ptk_app/features/home/view/home_screen.dart';
import 'package:ptk_app/features/onboarding/view/onboarding_screen.dart';
import 'package:ptk_app/features/splash/view/splash_screen.dart';
import 'package:ptk_app/shared/theme/app_theme.dart';
import 'package:ptk_app/shared/theme/theme_bloc.dart';
import 'package:ptk_app/shared/widgets/app_background.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ptk_app/features/home/bloc/favorites_bloc.dart';
import 'package:ptk_app/shared/utils/app_router.dart';
import 'package:ptk_app/shared/utils/pdf_intent_handler.dart';

void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  bool onboardingDone = false;
  ThemeMode initialThemeMode = ThemeMode.system;
  try {
    final prefs = await SharedPreferences.getInstance();
    onboardingDone = prefs.getBool('onboarding_complete') ?? false;
    final modeStr = prefs.getString('app_theme_mode');
    if (modeStr != null) {
      initialThemeMode = ThemeMode.values.firstWhere(
        (m) => m.name == modeStr,
        orElse: () => ThemeMode.system,
      );
    }
  } catch (_) {}

  // try-finally guarantees remove() fires even if runApp() throws
  try {
    runApp(PtkApp(
      showOnboarding: !onboardingDone,
      initialThemeMode: initialThemeMode,
    ));
  } finally {
    FlutterNativeSplash.remove();
  }
}

class PtkApp extends StatelessWidget {
  const PtkApp({
    required this.showOnboarding,
    this.initialThemeMode = ThemeMode.system,
    super.key,
  });
  final bool showOnboarding;
  final ThemeMode initialThemeMode;

  @override
  Widget build(BuildContext context) {
    final engine = SyncfusionPdfEngine();
    final repository = PdfFileRepository(engine: engine);

    // Initialize intent handler to catch open/share intents (splash screen shown only if showOnboarding is true)
    PdfIntentHandler.initialize(repository, showSplash: showOnboarding);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<PdfRepository>.value(value: repository),
        RepositoryProvider<PdfFileRepository>.value(value: repository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(
            create: (_) => ThemeBloc(initialThemeMode),
          ),
          BlocProvider<FavoritesBloc>(
            create: (_) => FavoritesBloc()..add(const LoadFavorites()),
          ),
        ],
        child: BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, state) {
            return MaterialApp(
              navigatorKey: AppRouter.navigatorKey,
              title: 'PrivacyToolKit',
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: state.themeMode,
              builder: (context, child) {
                return AppBackground(child: child ?? const SizedBox());
              },
              home: showOnboarding
                  ? SplashScreen(nextScreen: _OnboardingGate())
                  : const HomeScreen(),
            );
          },
        ),
      ),
    );
  }
}

class _OnboardingGate extends StatefulWidget {
  @override
  State<_OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<_OnboardingGate> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    if (_done) return const HomeScreen();
    return OnboardingScreen(onComplete: () => setState(() => _done = true));
  }
}
