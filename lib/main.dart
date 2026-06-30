import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/core/pdf_engine/syncfusion_pdf_engine.dart';
import 'package:ptk_app/data/repositories/pdf_file_repository.dart';
import 'package:ptk_app/features/home/view/home_screen.dart';
import 'package:ptk_app/features/onboarding/view/onboarding_screen.dart';
import 'package:ptk_app/shared/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  bool onboardingDone = false;
  try {
    final prefs = await SharedPreferences.getInstance();
    onboardingDone = prefs.getBool('onboarding_complete') ?? false;
  } catch (_) {}

  // try-finally guarantees remove() fires even if runApp() throws
  try {
    runApp(PtkApp(showOnboarding: !onboardingDone));
  } finally {
    FlutterNativeSplash.remove();
  }
}

class PtkApp extends StatelessWidget {
  const PtkApp({required this.showOnboarding, super.key});
  final bool showOnboarding;

  @override
  Widget build(BuildContext context) {
    final engine = SyncfusionPdfEngine();
    final repository = PdfFileRepository(engine: engine);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<PdfRepository>.value(value: repository),
        RepositoryProvider<PdfFileRepository>.value(value: repository),
      ],
      child: MaterialApp(
        title: 'PrivacyToolKit',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: showOnboarding
            ? _OnboardingGate()
            : const HomeScreen(),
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
