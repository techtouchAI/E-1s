import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'data/updates/app_update_service.dart';
import 'presentation/screens/landing_shell.dart';
import 'presentation/screens/onboarding_screen.dart';
import 'presentation/state/app_state.dart';
import 'presentation/widgets/app_update_prompt.dart';
import 'presentation/widgets/developer_info.dart';

class FirstIntApp extends StatelessWidget {
  FirstIntApp({super.key, required this.state, AppUpdateService? updateService})
      : updateService = updateService ?? AppUpdateService.instance;

  final AppState state;
  final AppUpdateService updateService;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: AnimatedBuilder(
        animation: state,
        builder: (BuildContext context, _) {
          return MaterialApp(
            title: '${state.gradeShortName} — الإنكليزي للمتوسط',
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar'),
            supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.light(fontFamily: state.appFont.family),
            darkTheme: AppTheme.dark(fontFamily: state.appFont.family),
            themeMode: state.themeMode,
            builder: (BuildContext context, Widget? child) {
              final media = MediaQuery.of(context);
              return Directionality(
                textDirection: TextDirection.rtl,
                child: MediaQuery(
                  data: media.copyWith(textScaler: TextScaler.linear(state.textScale)),
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            home: state.needsOnboarding
                ? const OnboardingScreen()
                : _DeveloperInfoGate(updateService: updateService, child: const LandingShell()),
          );
        },
      ),
    );
  }
}

/// Runs first-launch information and release-update checks after onboarding.
class _DeveloperInfoGate extends StatefulWidget {
  const _DeveloperInfoGate({required this.child, required this.updateService});

  final Widget child;
  final AppUpdateService updateService;

  @override
  State<_DeveloperInfoGate> createState() => _DeveloperInfoGateState();
}

class _DeveloperInfoGateState extends State<_DeveloperInfoGate> {
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showOnce());
  }

  Future<void> _showOnce() async {
    if (_checked || !mounted) return;
    _checked = true;
    final state = AppScope.read(context);
    if (!state.progress.developerInfoSeen) {
      await showDialog<void>(
        context: context,
        builder: (BuildContext context) => const DeveloperInfoDialog(),
      );
      state.markDeveloperInfoSeen();
    }
    if (!mounted) return;

    // Run once on app startup, after the existing first-launch information
    // dialog. Update checks are best-effort and never block normal use.
    final result = await widget.updateService.checkForUpdate();
    if (!mounted || result.status != UpdateCheckStatus.updateAvailable) return;
    await showAppUpdatePrompt(
      context,
      update: result.update!,
      service: widget.updateService,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
