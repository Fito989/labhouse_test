import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_empty.dart';
import '../../../shared/widgets/app_error.dart';
import '../../../shared/widgets/station_list_skeleton.dart';
import '../../../shared/widgets/station_tile.dart';
import '../cubit/search_cubit.dart';
import '../cubit/search_state.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.searchTab)),
      body: BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.shadow.withValues(alpha: 0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  onChanged: (q) => context.read<SearchCubit>().queryChanged(q),
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: state.query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded),
                            tooltip: l10n.retry,
                            onPressed: () {
                              _controller.clear();
                              context.read<SearchCubit>().clearFilters();
                            },
                          ),
                  ),
                ),
              ),
            ),
            _Filters(state: state),
            Expanded(
              child: _Results(state: state, l10n: l10n),
            ),
          ],
        ),
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.state});

  final SearchState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (state.tags.isNotEmpty)
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: state.tags.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final tag = state.tags[i];
                return Center(
                  child: ChoiceChip(
                    label: Text(tag),
                    selected: state.selectedTag == tag,
                    onSelected: (_) => cubit.toggleTag(tag),
                  ),
                );
              },
            ),
          ),
        if (state.countries.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: DropdownMenu<String?>(
              initialSelection: state.selectedCountry,
              hintText: 'Country',
              enableFilter: true,
              requestFocusOnTap: true,
              expandedInsets: EdgeInsets.zero,
              leadingIcon: const Icon(Icons.public_rounded),
              onSelected: cubit.selectCountry,
              dropdownMenuEntries: [
                const DropdownMenuEntry<String?>(
                  value: null,
                  label: 'All countries',
                ),
                ...state.countries.map(
                  (c) => DropdownMenuEntry<String?>(value: c, label: c),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.state, required this.l10n});

  final SearchState state;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      SearchStatus.idle => AppEmpty(
        icon: Icons.search_rounded,
        title: l10n.searchPrompt,
        message: l10n.searchPromptMessage,
      ),
      SearchStatus.loading => const StationListSkeleton(),
      SearchStatus.empty => AppEmpty(
        icon: Icons.search_off_rounded,
        title: l10n.noResultsTitle,
        message: l10n.noResultsMessage,
      ),
      SearchStatus.failure => AppError(
        message: state.failure?.message ?? l10n.errorTitle,
        onRetry: () => context.read<SearchCubit>().retry(),
      ),
      SearchStatus.success => ListView.builder(
        padding: const EdgeInsets.only(top: 4, bottom: 16),
        itemCount: state.stations.length,
        itemBuilder: (context, i) => StationTile(station: state.stations[i]),
      ),
    };
  }
}
