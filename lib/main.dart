import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'app/app.dart';
import 'app/di/injection.dart';
import 'presentation/features/favorites/cubit/favorites_cubit.dart';
import 'presentation/features/player/cubit/player_cubit.dart';
import 'presentation/features/player/cubit/sleep_timer_cubit.dart';
import 'presentation/features/settings/cubit/theme_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Enables background playback + lock-screen/notification controls (X2).
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.polbernal.wavelength.audio',
    androidNotificationChannelName: 'Wavelength playback',
    androidNotificationOngoing: true,
  );

  await configureDependencies();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<ThemeCubit>()),
        BlocProvider.value(value: sl<PlayerCubit>()),
        BlocProvider.value(value: sl<FavoritesCubit>()),
        BlocProvider.value(value: sl<SleepTimerCubit>()),
      ],
      child: const WavelengthApp(),
    ),
  );
}
