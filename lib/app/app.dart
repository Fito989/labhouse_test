import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../l10n/generated/app_localizations.dart';
import '../presentation/features/settings/cubit/theme_cubit.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class WavelengthApp extends StatelessWidget {
  const WavelengthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, theme) {
        // The palette dictates brightness, so a single built theme is used for
        // both slots; themeMode is irrelevant.
        final data = AppTheme.build(theme.seed, theme.brightness);
        return MaterialApp.router(
          title: 'Wavelength',
          debugShowCheckedModeBanner: false,
          theme: data,
          darkTheme: data,
          themeMode: ThemeMode.light,
          themeAnimationDuration: const Duration(milliseconds: 450),
          themeAnimationCurve: Curves.easeOutCubic,
          routerConfig: appRouter,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        );
      },
    );
  }
}
