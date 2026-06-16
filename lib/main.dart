import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'app/app.dart';
import 'app/di/injection.dart';
import 'presentation/features/favorites/cubit/favorites_cubit.dart';
import 'presentation/features/player/cubit/player_cubit.dart';
import 'presentation/features/player/cubit/sleep_timer_cubit.dart';
import 'presentation/features/settings/cubit/locale_cubit.dart';
import 'presentation/features/settings/cubit/theme_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Background playback + lock-screen/notification controls (X2).
  // Best-effort: on some devices/emulators this native init can stall or fail,
  // and it must never block app startup — foreground playback still works
  // without it, so we time it out and carry on.
  await _initBackgroundAudio();

  await configureDependencies();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<ThemeCubit>()),
        BlocProvider.value(value: sl<LocaleCubit>()),
        BlocProvider.value(value: sl<PlayerCubit>()),
        BlocProvider.value(value: sl<FavoritesCubit>()),
        BlocProvider.value(value: sl<SleepTimerCubit>()),
      ],
      child: const WavelengthApp(),
    ),
  );
}

Future<void> _initBackgroundAudio() async {
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.polbernal.wavelength.audio',
      androidNotificationChannelName: 'Wavelength playback',
      androidNotificationOngoing: true,
    ).timeout(const Duration(seconds: 8));
  } catch (e, stackTrace) {
    // Degrade gracefully: keep the app usable even if background audio
    // couldn't be set up (e.g. on a flaky emulator).
    debugPrint('JustAudioBackground.init skipped: $e');
    debugPrintStack(stackTrace: stackTrace);
  }
}
