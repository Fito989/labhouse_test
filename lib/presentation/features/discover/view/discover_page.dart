import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_error.dart';
import '../../../shared/widgets/station_list_skeleton.dart';
import '../../../shared/widgets/station_tile.dart';
import '../cubit/stations_cubit.dart';
import '../cubit/stations_state.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        titleTextStyle: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
      body: BlocBuilder<StationsCubit, StationsState>(
        builder: (context, state) => switch (state) {
          StationsLoading() => const StationListSkeleton(),
          StationsError(:final failure) => AppError(
              message: failure.message,
              onRetry: () => context.read<StationsCubit>().load(),
            ),
          StationsLoaded(:final stations) => RefreshIndicator(
              onRefresh: () => context.read<StationsCubit>().load(),
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: stations.length,
                itemBuilder: (context, i) => StationTile(station: stations[i]),
              ),
            ),
        },
      ),
    );
  }
}
