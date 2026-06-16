import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_error.dart';
import '../../../shared/widgets/floating_nav_bar.dart';
import '../../../shared/widgets/station_list_skeleton.dart';
import '../../../shared/widgets/station_tile.dart';
import '../../player/cubit/player_cubit.dart';
import '../../player/cubit/player_state.dart';
import '../cubit/stations_cubit.dart';
import '../cubit/stations_state.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final playing = context.select<PlayerCubit, bool>(
      (c) => c.state is! PlayerStopped,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: BlocBuilder<StationsCubit, StationsState>(
        builder: (context, state) {
          final Widget child = switch (state) {
            StationsLoading() => const StationListSkeleton(
              key: ValueKey('loading'),
            ),
            StationsError(:final failure) => AppError(
              key: const ValueKey('error'),
              message: failure.message,
              onRetry: () => context.read<StationsCubit>().load(),
            ),
            StationsLoaded(:final stations) => RefreshIndicator(
              key: const ValueKey('loaded'),
              onRefresh: () => context.read<StationsCubit>().load(),
              child: ListView.builder(
                padding: EdgeInsets.only(
                  top: 16,
                  bottom: homeBottomInset(context, playing: playing),
                ),
                itemCount: stations.length,
                itemBuilder: (context, i) => StationTile(station: stations[i]),
              ),
            ),
          };

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: child,
          );
        },
      ),
    );
  }
}
